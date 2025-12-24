import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/config/build_config.dart';
import '../../../../app/di/injection.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/theme/typography.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_loading_indicator.dart';
import '../../../auth/domain/use_cases/get_current_user.dart';
import '../../../location/domain/usecases/watch_device_location.dart';
import '../../../location/presentation/cubit/device_location_cubit.dart';
import '../../../location/presentation/cubit/device_location_state.dart';
import '../../../location/presentation/cubit/location_permission_cubit.dart';
import '../../../location/presentation/cubit/location_permission_state.dart';
import '../../../map/domain/use_cases/get_map_availability.dart';
import '../../../map/presentation/bloc/map_availability_cubit.dart';
import '../../../map/presentation/bloc/map_availability_state.dart';
import '../../domain/entities/lat_lng.dart';
import '../../domain/entities/trip.dart';
import '../../domain/usecases/fetch_route_polyline.dart';
import '../../domain/usecases/update_trip_status.dart';
import '../../domain/usecases/watch_driver_trip.dart';
import '../bloc/driver_trip_cubit.dart';
import '../bloc/driver_trip_state.dart';

class DriverTripPage extends StatefulWidget {
  const DriverTripPage({super.key});

  @override
  State<DriverTripPage> createState() => _DriverTripPageState();
}

class _DriverTripPageState extends State<DriverTripPage> {
  late final String _driverId;
  late final String _driverName;
  late final FetchRoutePolylineUseCase _fetchRoutePolylineUseCase;

  GoogleMapController? _mapController;
  Trip? _activeTrip;
  LatLng? _driverPosition;
  List<LatLng> _routePolyline = [];
  String? _routeMessage;
  bool _isRouting = false;
  TripStatus? _lastRouteStatus;
  LatLng? _lastRouteOrigin;
  LatLng? _lastRouteDestination;

  static const CameraPosition _fallbackCameraPosition = CameraPosition(
    target: LatLng(37.7749, -122.4194),
    zoom: 13.2,
  );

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
        'DriverTripPage: no authenticated user, using session id $_driverId.',
      );
    }
    _fetchRoutePolylineUseCase = serviceLocator<FetchRoutePolylineUseCase>();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  void _handleTripUpdate(DriverTripState state) {
    final trip = state.trip;
    if (trip == null) {
      if (_activeTrip != null) {
        log('DriverTripPage: active trip cleared.', name: 'DriverTripPage');
      }
      setState(() {
        _activeTrip = null;
        _routePolyline = [];
        _routeMessage = null;
        _lastRouteStatus = null;
        _lastRouteOrigin = null;
        _lastRouteDestination = null;
      });
      return;
    }

    if (trip != _activeTrip) {
      log(
        'DriverTripPage: active trip updated tripId=${trip.id}.',
        name: 'DriverTripPage',
      );
      setState(() {
        _activeTrip = trip;
      });
    }
    _maybeFetchRoute(trip: trip);
  }

  void _handleLocationUpdate(DeviceLocationState state) {
    final location = state.location;
    if (state.status != DeviceLocationStatus.active || location == null) {
      return;
    }
    final updated = LatLng(location.latitude, location.longitude);
    if (_driverPosition == null ||
        !_isSamePoint(_driverPosition!, updated)) {
      setState(() {
        _driverPosition = updated;
      });
    }
    final trip = _activeTrip;
    if (trip != null) {
      _maybeFetchRoute(trip: trip);
    }
  }

  Future<void> _maybeFetchRoute({required Trip trip}) async {
    final plan = _resolveRoutePlan(trip);
    if (plan == null) {
      if (_routePolyline.isNotEmpty) {
        setState(() {
          _routePolyline = [];
          _routeMessage = null;
          _lastRouteStatus = null;
          _lastRouteOrigin = null;
          _lastRouteDestination = null;
        });
      }
      return;
    }

    final origin = plan.origin;
    final destination = plan.destination;
    final shouldSkip = _lastRouteStatus == trip.status &&
        _lastRouteOrigin != null &&
        _lastRouteDestination != null &&
        _isSamePoint(_lastRouteOrigin!, origin) &&
        _isSamePoint(_lastRouteDestination!, destination);
    if (shouldSkip || _isRouting) {
      return;
    }

    log(
      'DriverTripPage: fetching route for ${trip.status.name}.',
      name: 'DriverTripPage',
    );
    setState(() {
      _isRouting = true;
      _routeMessage = null;
    });

    try {
      final points = await _fetchRoutePolylineUseCase.execute(
        pickup: _toEntity(origin),
        destination: _toEntity(destination),
      );
      setState(() {
        _routePolyline = points
            .map((point) => LatLng(point.latitude, point.longitude))
            .toList();
        _lastRouteStatus = trip.status;
        _lastRouteOrigin = origin;
        _lastRouteDestination = destination;
        _isRouting = false;
      });
    } catch (error, stackTrace) {
      log(
        'DriverTripPage: failed to fetch route polyline.',
        name: 'DriverTripPage',
        error: error,
        stackTrace: stackTrace,
      );
      setState(() {
        _isRouting = false;
        _routeMessage = 'Unable to load route right now.';
      });
    }
  }

  ({LatLng origin, LatLng destination})? _resolveRoutePlan(Trip trip) {
    final pickup = LatLng(trip.pickup.latitude, trip.pickup.longitude);
    final destination = LatLng(
      trip.destination.latitude,
      trip.destination.longitude,
    );

    switch (trip.status) {
      case TripStatus.accepted:
        return (
          origin: _driverPosition ?? pickup,
          destination: pickup,
        );
      case TripStatus.arrived:
      case TripStatus.started:
        return (
          origin: _driverPosition ?? pickup,
          destination: destination,
        );
      case TripStatus.requested:
      case TripStatus.completed:
      case TripStatus.cancelled:
        return null;
    }
  }

  bool _isSamePoint(LatLng first, LatLng second) {
    return (first.latitude - second.latitude).abs() < 0.000001 &&
        (first.longitude - second.longitude).abs() < 0.000001;
  }

  LatLngEntity _toEntity(LatLng latLng) {
    return LatLngEntity(latitude: latLng.latitude, longitude: latLng.longitude);
  }

  Future<void> _openExternalNavigation(Trip trip) async {
    final destination = _resolveExternalDestination(trip);
    final origin = _driverPosition;
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '${origin == null ? '' : '&origin=${origin.latitude},${origin.longitude}'}'
      '&destination=${destination.latitude},${destination.longitude}'
      '&travelmode=driving',
    );
    log('DriverTripPage: opening external navigation.',
        name: 'DriverTripPage');
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched) {
      log(
        'DriverTripPage: failed to launch Google Maps.',
        name: 'DriverTripPage',
      );
    }
  }

  LatLng _resolveExternalDestination(Trip trip) {
    if (trip.status == TripStatus.accepted) {
      return LatLng(trip.pickup.latitude, trip.pickup.longitude);
    }
    return LatLng(trip.destination.latitude, trip.destination.longitude);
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
          create: (_) => DriverTripCubit(
            watchDriverTripUseCase: serviceLocator<WatchDriverTripUseCase>(),
            updateTripStatusUseCase: serviceLocator<UpdateTripStatusUseCase>(),
          )..initialize(_driverId),
        ),
      ],
      child: _DriverTripView(
        driverId: _driverId,
        driverName: _driverName,
        onTripUpdated: _handleTripUpdate,
        onLocationUpdated: _handleLocationUpdate,
        onOpenExternalNavigation: _openExternalNavigation,
        buildMapLayer: _buildMapLayer,
        routeMessage: _routeMessage,
      ),
    );
  }

  Widget _buildMapLayer(BuildContext context, DriverTripState state) {
    return BlocBuilder<MapAvailabilityCubit, MapAvailabilityState>(
      builder: (context, availabilityState) {
        if (!BuildConfig.enableGoogleMaps) {
          return const _MapUnavailable(
            message:
                'Google Maps is disabled for this build. Use the mobile app for navigation.',
          );
        }

        if (availabilityState.status == MapAvailabilityStatus.loading) {
          return const Center(child: AppLoadingIndicator());
        }

        if (availabilityState.status == MapAvailabilityStatus.unavailable) {
          return _MapUnavailable(
            message: availabilityState.message ??
                'Google Maps is unavailable right now.',
          );
        }

        final trip = state.trip;
        if (trip == null) {
          return const _MapUnavailable(
            message: 'No active trip assigned yet.',
          );
        }

        final markers = <Marker>{
          Marker(
            markerId: const MarkerId('pickup'),
            position: LatLng(trip.pickup.latitude, trip.pickup.longitude),
            infoWindow: const InfoWindow(title: 'Pickup'),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueGreen,
            ),
          ),
          Marker(
            markerId: const MarkerId('destination'),
            position: LatLng(trip.destination.latitude, trip.destination.longitude),
            infoWindow: const InfoWindow(title: 'Destination'),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueRed,
            ),
          ),
        };

        if (_driverPosition != null) {
          markers.add(
            Marker(
              markerId: MarkerId('driver-$_driverId'),
              position: _driverPosition!,
              infoWindow: InfoWindow(title: _driverName),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueAzure,
              ),
            ),
          );
        }

        final polylines = _routePolyline.isEmpty
            ? <Polyline>{}
            : {
                Polyline(
                  polylineId: const PolylineId('route'),
                  points: _routePolyline,
                  color: Theme.of(context).colorScheme.primary,
                  width: 5,
                ),
              };

        final target = _driverPosition ??
            LatLng(trip.pickup.latitude, trip.pickup.longitude);

        return GoogleMap(
          initialCameraPosition: CameraPosition(
            target: target,
            zoom: _fallbackCameraPosition.zoom,
          ),
          markers: markers,
          polylines: polylines,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          onMapCreated: (controller) {
            _mapController = controller;
            log('DriverTripPage: map ready.', name: 'DriverTripPage');
          },
        );
      },
    );
  }
}

class _DriverTripView extends StatelessWidget {
  const _DriverTripView({
    required this.driverId,
    required this.driverName,
    required this.onTripUpdated,
    required this.onLocationUpdated,
    required this.onOpenExternalNavigation,
    required this.buildMapLayer,
    required this.routeMessage,
  });

  final String driverId;
  final String driverName;
  final ValueChanged<DriverTripState> onTripUpdated;
  final ValueChanged<DeviceLocationState> onLocationUpdated;
  final Future<void> Function(Trip trip) onOpenExternalNavigation;
  final Widget Function(BuildContext context, DriverTripState state)
      buildMapLayer;
  final String? routeMessage;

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
                state.status == LocationPermissionStatusType.permanentlyDenied) {
              context.read<DeviceLocationCubit>().stop();
            }
          },
        ),
        BlocListener<DeviceLocationCubit, DeviceLocationState>(
          listener: (context, state) => onLocationUpdated(state),
        ),
        BlocListener<DriverTripCubit, DriverTripState>(
          listener: (context, state) => onTripUpdated(state),
        ),
      ],
      child: Scaffold(
        body: BlocBuilder<DriverTripCubit, DriverTripState>(
          builder: (context, tripState) {
            return Stack(
              children: [
                buildMapLayer(context, tripState),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.of(context).maybePop(),
                              icon: const Icon(Icons.arrow_back),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              'Active trip',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _DriverTripStatusCard(
                          state: tripState,
                          driverName: driverName,
                        ),
                        if (routeMessage != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          AppBanner(
                            title: 'Route update',
                            message: routeMessage!,
                            variant: AppBannerVariant.warning,
                          ),
                        ],
                        const Spacer(),
                        _DriverTripActions(
                          state: tripState,
                          onOpenChat: tripState.trip == null
                              ? null
                              : () {
                                  Navigator.of(context).pushNamed(
                                    AppRoutes.chat,
                                    arguments: tripState.trip!.id,
                                  );
                                },
                          onOpenExternalNavigation: tripState.trip == null
                              ? null
                              : () => onOpenExternalNavigation(tripState.trip!),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DriverTripStatusCard extends StatelessWidget {
  const _DriverTripStatusCard({
    required this.state,
    required this.driverName,
  });

  final DriverTripState state;
  final String driverName;

  @override
  Widget build(BuildContext context) {
    if (state.status == DriverTripStatus.loading && state.trip == null) {
      return const AppCard(
        margin: EdgeInsets.zero,
        child: AppLoadingIndicator(),
      );
    }

    if (state.status == DriverTripStatus.failure && state.message != null) {
      return AppBanner(
        title: 'Trip update failed',
        message: state.message!,
        variant: AppBannerVariant.error,
      );
    }

    final trip = state.trip;
    if (trip == null) {
      return AppCard(
        margin: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'No active trip',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text('Head to incoming requests to accept a ride.'),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'View incoming requests',
              variant: AppButtonVariant.secondary,
              isFullWidth: true,
              onPressed: () {
                Navigator.of(context).pushNamed(AppRoutes.driverRequests);
              },
            ),
          ],
        ),
      );
    }

    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Driver: $driverName',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Client: ${trip.clientId}'),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Pickup: ${_formatLatLng(trip.pickup)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            'Destination: ${_formatLatLng(trip.destination)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text('Status: ${trip.status.name.toUpperCase()}'),
          const SizedBox(height: AppSpacing.xs),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: 'Distance: ', style: textTheme.bodyMedium),
                TextSpan(
                  text: '${trip.distanceKm.toStringAsFixed(2)} km',
                  style: textTheme.distanceSecondary,
                ),
                TextSpan(text: ' • ', style: textTheme.bodyMedium),
                TextSpan(
                  text: '${trip.durationMinutes} min',
                  style: textTheme.etaPrimary,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Fare: ${trip.estimatedPrice.toStringAsFixed(2)}',
            style: textTheme.priceLarge,
          ),
        ],
      ),
    );
  }

  String _formatLatLng(LatLngEntity location) {
    return '${location.latitude.toStringAsFixed(4)}, '
        '${location.longitude.toStringAsFixed(4)}';
  }
}

class _DriverTripActions extends StatelessWidget {
  const _DriverTripActions({
    required this.state,
    required this.onOpenChat,
    required this.onOpenExternalNavigation,
  });

  final DriverTripState state;
  final VoidCallback? onOpenChat;
  final VoidCallback? onOpenExternalNavigation;

  @override
  Widget build(BuildContext context) {
    final trip = state.trip;
    final isAccepted = trip?.status == TripStatus.accepted;
    final isArrived = trip?.status == TripStatus.arrived;
    final isStarted = trip?.status == TripStatus.started;

    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            label: 'Arrived',
            isFullWidth: true,
            onPressed: isAccepted
                ? () => context.read<DriverTripCubit>().updateStatus(
                      tripId: trip!.id,
                      status: TripStatus.arrived,
                    )
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Start trip',
            isFullWidth: true,
            onPressed: isArrived
                ? () => context.read<DriverTripCubit>().updateStatus(
                      tripId: trip!.id,
                      status: TripStatus.started,
                    )
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'End trip',
            variant: AppButtonVariant.danger,
            isFullWidth: true,
            onPressed: isStarted
                ? () => context.read<DriverTripCubit>().updateStatus(
                      tripId: trip!.id,
                      status: TripStatus.completed,
                    )
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Open in Google Maps',
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
            onPressed: onOpenExternalNavigation,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Chat',
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
            onPressed: onOpenChat,
          ),
        ],
      ),
    );
  }
}

class _MapUnavailable extends StatelessWidget {
  const _MapUnavailable({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: AppBanner(
          title: 'Map unavailable',
          message: message,
          variant: AppBannerVariant.warning,
        ),
      ),
    );
  }
}
