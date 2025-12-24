import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/theme/typography.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_loading_indicator.dart';
import '../../../auth/domain/use_cases/get_current_user.dart';
import '../../../location/presentation/cubit/device_location_cubit.dart';
import '../../../location/presentation/cubit/device_location_state.dart';
import '../../../location/presentation/cubit/location_permission_cubit.dart';
import '../../../location/presentation/cubit/location_permission_state.dart';
import '../../../location/domain/usecases/watch_device_location.dart';
import '../../../map/domain/use_cases/get_map_availability.dart';
import '../../../map/presentation/bloc/map_availability_cubit.dart';
import '../../../map/presentation/bloc/map_availability_state.dart';
import '../../../map/presentation/widgets/map_view.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/lat_lng.dart';
import '../../../trips/domain/usecases/update_trip_status.dart';
import '../../../trips/domain/usecases/watch_driver_trip.dart';
import '../../../trips/presentation/pages/driver_incoming_request_page.dart';
import '../../../trips/presentation/pages/driver_trip_page.dart';
import '../../../trips/presentation/bloc/driver_trip_cubit.dart';
import '../../../trips/presentation/bloc/driver_trip_state.dart';
import '../bloc/driver_status_cubit.dart';
import '../bloc/driver_status_state.dart';
import '../../domain/usecases/set_driver_availability.dart';
import '../../domain/usecases/watch_available_drivers.dart';

class DriverHomePage extends StatefulWidget {
  const DriverHomePage({super.key});

  @override
  State<DriverHomePage> createState() => _DriverHomePageState();
}

class _DriverHomePageState extends State<DriverHomePage> {
  late final String _driverId;
  late final String _driverName;

  @override
  void initState() {
    super.initState();
    final account = serviceLocator<GetCurrentUserUseCase>().execute();
    _driverId =
        account?.id ??
        'driver-session-${DateTime.now().millisecondsSinceEpoch}';
    _driverName = account?.name ?? 'Driver';
    if (account == null) {
      debugPrint(
        'DriverHomePage: no authenticated user, using session id $_driverId.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => MapAvailabilityCubit(
            useCase: serviceLocator<GetMapAvailabilityUseCase>(),
          )..loadAvailability(),
        ),
        BlocProvider(
          create: (_) =>
              serviceLocator<LocationPermissionCubit>()..initialize(),
        ),
        BlocProvider(
          create: (_) => DeviceLocationCubit(
            watchDeviceLocationUseCase:
                serviceLocator<WatchDeviceLocationUseCase>(),
          ),
        ),
        BlocProvider(
          create: (_) => DriverStatusCubit(
            watchAvailableDriversUseCase:
                serviceLocator<WatchAvailableDriversUseCase>(),
            setDriverAvailabilityUseCase:
                serviceLocator<SetDriverAvailabilityUseCase>(),
          )..initialize(_driverId),
        ),
        BlocProvider(
          create: (_) => DriverTripCubit(
            watchDriverTripUseCase: serviceLocator<WatchDriverTripUseCase>(),
            updateTripStatusUseCase: serviceLocator<UpdateTripStatusUseCase>(),
          )..initialize(_driverId),
        ),
      ],
      child: _DriverHomeView(driverId: _driverId, driverName: _driverName),
    );
  }
}

class _DriverHomeView extends StatefulWidget {
  const _DriverHomeView({required this.driverId, required this.driverName});

  final String driverId;
  final String driverName;

  @override
  State<_DriverHomeView> createState() => _DriverHomeViewState();
}

class _DriverHomeViewState extends State<_DriverHomeView> {
  static const CameraPosition _fallbackCameraPosition = CameraPosition(
    target: LatLng(37.7749, -122.4194),
    zoom: 13.2,
  );

  GoogleMapController? _mapController;
  LatLng? _currentPosition;
  bool _mapReady = false;

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  void _handleLocationUpdate(DeviceLocationState state) {
    if (state.status != DeviceLocationStatus.active || state.location == null) {
      return;
    }
    final location = state.location!;
    final newPosition = LatLng(location.latitude, location.longitude);
    if (_currentPosition == newPosition) {
      return;
    }
    setState(() {
      _currentPosition = newPosition;
    });
    if (_mapReady) {
      _mapController?.animateCamera(CameraUpdate.newLatLng(newPosition));
    }
  }

  void _handleMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _mapReady = true;
    final current = _currentPosition;
    if (current != null) {
      _mapController?.moveCamera(CameraUpdate.newLatLng(current));
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<LocationPermissionCubit, LocationPermissionState>(
          listener: (context, state) {
            if (state.status == LocationPermissionStatusType.granted) {
              context.read<DeviceLocationCubit>().start();
            }
            if (state.status == LocationPermissionStatusType.denied ||
                state.status ==
                    LocationPermissionStatusType.permanentlyDenied) {
              context.read<DeviceLocationCubit>().stop();
            }
          },
        ),
        BlocListener<DeviceLocationCubit, DeviceLocationState>(
          listener: (context, state) => _handleLocationUpdate(state),
        ),
      ],
      child: Stack(
        children: [
          BlocBuilder<MapAvailabilityCubit, MapAvailabilityState>(
            builder: (context, availabilityState) {
              if (availabilityState.status == MapAvailabilityStatus.loading) {
                return const Center(child: AppLoadingIndicator());
              }

              if (availabilityState.status ==
                  MapAvailabilityStatus.unavailable) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: AppBanner(
                      title: 'Map unavailable',
                      message:
                          availabilityState.message ??
                          'Google Maps is unavailable right now.',
                      variant: AppBannerVariant.warning,
                    ),
                  ),
                );
              }

              return BlocBuilder<DeviceLocationCubit, DeviceLocationState>(
                builder: (context, locationState) {
                  final position =
                      _currentPosition ?? _fallbackCameraPosition.target;
                  final markers = <Marker>{
                    Marker(
                      markerId: MarkerId(widget.driverId),
                      position: position,
                      infoWindow: InfoWindow(title: widget.driverName),
                    ),
                  };

                  return MapView(
                    markers: markers,
                    cameraPosition: CameraPosition(
                      target: position,
                      zoom: _fallbackCameraPosition.zoom,
                    ),
                    myLocationEnabled:
                        locationState.status == DeviceLocationStatus.active,
                    onCameraMove: (_) {},
                    onMapCreated: _handleMapCreated,
                  );
                },
              );
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  _DriverAvailabilityCard(driverName: widget.driverName),
                  const SizedBox(height: AppSpacing.md),
                  BlocBuilder<LocationPermissionCubit, LocationPermissionState>(
                    builder: (context, state) {
                      final banner = _buildPermissionBanner(context, state);
                      if (banner == null) {
                        return const SizedBox.shrink();
                      }
                      return banner;
                    },
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: _DriverTripPanel(),
            ),
          ),
        ],
      ),
    );
  }

  Widget? _buildPermissionBanner(
    BuildContext context,
    LocationPermissionState state,
  ) {
    switch (state.status) {
      case LocationPermissionStatusType.denied:
        return AppBanner(
          title: 'Location access needed',
          message:
              state.message ??
              'Enable location to broadcast your position to riders.',
          variant: AppBannerVariant.warning,
          action: AppButton(
            label: 'Allow',
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                context.read<LocationPermissionCubit>().requestPermission(),
          ),
        );
      case LocationPermissionStatusType.permanentlyDenied:
        return AppBanner(
          title: 'Location blocked',
          message:
              state.message ?? 'Open settings to enable location permissions.',
          variant: AppBannerVariant.error,
          action: AppButton(
            label: 'Open settings',
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                context.read<LocationPermissionCubit>().openSettings(),
          ),
        );
      case LocationPermissionStatusType.failure:
        return AppBanner(
          title: 'Location unavailable',
          message:
              state.message ?? 'We could not confirm your location permission.',
          variant: AppBannerVariant.error,
        );
      case LocationPermissionStatusType.requesting:
      case LocationPermissionStatusType.granted:
      case LocationPermissionStatusType.initial:
        return null;
    }
  }
}

class _DriverAvailabilityCard extends StatelessWidget {
  const _DriverAvailabilityCard({required this.driverName});

  final String driverName;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverStatusCubit, DriverStatusState>(
      builder: (context, state) {
        return AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, $driverName',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    state.isOnline ? 'You are online' : 'You are offline',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Switch(
                    value: state.isOnline,
                    onChanged: state.isSaving
                        ? null
                        : (value) => context
                              .read<DriverStatusCubit>()
                              .setAvailability(value),
                  ),
                ],
              ),
              if (state.isSaving)
                const Padding(
                  padding: EdgeInsets.only(top: AppSpacing.sm),
                  child: LinearProgressIndicator(),
                ),
              if (state.status == DriverStatusType.failure)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(
                    state.message ?? 'Unable to update availability.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _DriverTripPanel extends StatelessWidget {
  const _DriverTripPanel();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverTripCubit, DriverTripState>(
      builder: (context, state) {
        if (state.status == DriverTripStatus.loading && state.trip == null) {
          return const AppCard(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: AppLoadingIndicator(),
            ),
          );
        }

        final trip = state.trip;
        if (trip == null) {
          return AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No active trip',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Check incoming requests to accept your next ride.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: 'View incoming requests',
                  isFullWidth: true,
                  onPressed: () {
                    log(
                      'DriverHomePage: navigating to incoming requests.',
                      name: 'DriverHomePage',
                    );
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        settings: const RouteSettings(
                          name: AppRoutes.driverRequests,
                        ),
                        builder: (_) => const DriverIncomingRequestPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        }

        final action = _TripAction.fromTrip(trip);
        return AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Current trip',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Client: ${trip.clientId}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Pickup: ${_formatLatLng(trip.pickup)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                'Destination: ${_formatLatLng(trip.destination)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                children: [
                  _TripPill(
                    label: 'Status',
                    value: _labelForStatus(trip.status),
                  ),
                  _TripPill(
                    label: 'Fare',
                    value: '\$${trip.estimatedPrice.toStringAsFixed(2)}',
                    valueStyle: Theme.of(context).textTheme.priceLarge,
                  ),
                  _TripPill(
                    label: 'Distance',
                    value: '${trip.distanceKm.toStringAsFixed(1)} km',
                    valueStyle: Theme.of(context).textTheme.distanceSecondary,
                  ),
                  _TripPill(
                    label: 'ETA',
                    value: '${trip.durationMinutes} min',
                    valueStyle: Theme.of(context).textTheme.etaPrimary,
                  ),
                ],
              ),
              if (state.status == DriverTripStatus.failure)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(
                    state.message ?? 'Unable to update trip.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (action != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.lg),
                  child: AppButton(
                    label: action.label,
                    isFullWidth: true,
                    onPressed: () {
                      log(
                        'DriverHomePage: updating trip ${trip.id} '
                        'to ${action.nextStatus.name}.',
                        name: 'DriverHomePage',
                      );
                      context.read<DriverTripCubit>().updateStatus(
                        tripId: trip.id,
                        status: action.nextStatus,
                      );
                    },
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Open trip details',
                variant: AppButtonVariant.secondary,
                isFullWidth: true,
                onPressed: () {
                  log(
                    'DriverHomePage: opening active trip details.',
                    name: 'DriverHomePage',
                  );
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      settings: const RouteSettings(name: AppRoutes.trip),
                      builder: (_) => const DriverTripPage(),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  String _labelForStatus(TripStatus status) {
    switch (status) {
      case TripStatus.requested:
        return 'Requested';
      case TripStatus.accepted:
        return 'Accepted';
      case TripStatus.arrived:
        return 'Arrived';
      case TripStatus.started:
        return 'In progress';
      case TripStatus.completed:
        return 'Completed';
      case TripStatus.cancelled:
        return 'Cancelled';
    }
  }

  String _formatLatLng(LatLngEntity location) {
    return '${location.latitude.toStringAsFixed(4)}, '
        '${location.longitude.toStringAsFixed(4)}';
  }
}

class _TripPill extends StatelessWidget {
  const _TripPill({
    required this.label,
    required this.value,
    this.valueStyle,
  });

  final String label;
  final String value;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final baseStyle = textTheme.bodySmall;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '$label: ', style: baseStyle),
            TextSpan(text: value, style: valueStyle ?? baseStyle),
          ],
        ),
      ),
    );
  }
}

class _TripAction {
  const _TripAction({required this.label, required this.nextStatus});

  final String label;
  final TripStatus nextStatus;

  static _TripAction? fromTrip(Trip trip) {
    switch (trip.status) {
      case TripStatus.requested:
        return const _TripAction(
          label: 'Accept trip',
          nextStatus: TripStatus.accepted,
        );
      case TripStatus.accepted:
        return const _TripAction(
          label: 'Mark arrival',
          nextStatus: TripStatus.arrived,
        );
      case TripStatus.arrived:
        return const _TripAction(
          label: 'Start trip',
          nextStatus: TripStatus.started,
        );
      case TripStatus.started:
        return const _TripAction(
          label: 'End trip',
          nextStatus: TripStatus.completed,
        );
      case TripStatus.completed:
      case TripStatus.cancelled:
        return null;
    }
  }
}
