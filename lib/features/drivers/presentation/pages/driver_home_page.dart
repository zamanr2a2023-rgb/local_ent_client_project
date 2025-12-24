import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/map_availability_messages.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/router/app_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/theme/typography.dart';
import '../../../../app/widgets/app_account_sheet.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_loading_indicator.dart';
import '../../../auth/domain/use_cases/get_current_user.dart';
import '../../../auth/domain/use_cases/sign_out.dart';
import '../../../location/presentation/cubit/device_location_cubit.dart';
import '../../../location/presentation/cubit/device_location_state.dart';
import '../../../location/presentation/cubit/location_permission_cubit.dart';
import '../../../location/presentation/cubit/location_permission_failure_reason.dart';
import '../../../location/presentation/cubit/location_permission_state.dart';
import '../../../location/domain/usecases/watch_device_location.dart';
import '../../../map/domain/use_cases/get_map_availability.dart';
import '../../../map/presentation/bloc/map_availability_cubit.dart';
import '../../../map/presentation/bloc/map_availability_state.dart';
import '../../../map/presentation/styles/map_style.dart';
import '../../../map/presentation/styles/map_visual_style.dart';
import '../../../map/presentation/widgets/map_view.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/lat_lng.dart';
import '../../../trips/domain/usecases/update_trip_status.dart';
import '../../../trips/domain/usecases/watch_driver_trip.dart';
import '../../../trips/presentation/pages/driver_incoming_request_page.dart';
import '../../../trips/presentation/pages/driver_trip_page.dart';
import '../../../trips/presentation/bloc/driver_trip_cubit.dart';
import '../../../trips/presentation/bloc/driver_trip_failure_reason.dart';
import '../../../trips/presentation/bloc/driver_trip_state.dart';
import '../bloc/driver_status_cubit.dart';
import '../bloc/driver_status_failure_reason.dart';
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
  String? _driverName;
  bool _didSetDefaultName = false;

  @override
  void initState() {
    super.initState();
    final account = serviceLocator<GetCurrentUserUseCase>().execute();
    _driverId =
        account?.id ??
        'driver-session-${DateTime.now().millisecondsSinceEpoch}';
    _driverName = account?.name;
    if (account == null) {
      debugPrint(
        'DriverHomePage: no authenticated user, using session id $_driverId.',
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_driverName == null && !_didSetDefaultName) {
      _driverName = context.l10n.defaultDriverName;
      _didSetDefaultName = true;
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
      child: _DriverHomeView(
        driverId: _driverId,
        driverName: _driverName ?? context.l10n.defaultDriverName,
      ),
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
                      title: context.l10n.mapUnavailableTitle,
                      message: mapAvailabilityMessage(
                        context,
                        availabilityState.reason,
                      ),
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
                    MapVisualStyle.driverMarker(
                      id: widget.driverId,
                      position: position,
                      label: widget.driverName,
                      isHighlighted: true,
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
                    mapStyle: MapStyle.premium,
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
                  _DriverHeaderCard(
                    driverName: widget.driverName,
                    onProfileTap: () =>
                        _openAccountSheet(context, widget.driverName),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const _DriverAvailabilityCard(),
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
          title: context.l10n.locationAccessNeededTitle,
          message: context.l10n.locationBroadcastNeededMessage,
          variant: AppBannerVariant.warning,
          action: AppButton(
            label: context.l10n.allowAction,
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                context.read<LocationPermissionCubit>().requestPermission(),
          ),
        );
      case LocationPermissionStatusType.permanentlyDenied:
        return AppBanner(
          title: context.l10n.locationBlockedTitle,
          message: context.l10n.locationBlockedSettingsMessage,
          variant: AppBannerVariant.error,
          action: AppButton(
            label: context.l10n.openSettingsAction,
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                context.read<LocationPermissionCubit>().openSettings(),
          ),
        );
      case LocationPermissionStatusType.failure:
        return AppBanner(
          title: context.l10n.locationUnavailableTitle,
          message: _locationFailureMessage(context, state.failureReason),
          variant: AppBannerVariant.error,
        );
      case LocationPermissionStatusType.requesting:
      case LocationPermissionStatusType.granted:
      case LocationPermissionStatusType.initial:
        return null;
    }
  }
}

class _DriverHeaderCard extends StatelessWidget {
  const _DriverHeaderCard({
    required this.driverName,
    required this.onProfileTap,
  });

  final String driverName;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      margin: EdgeInsets.zero,
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
            child: Text(_initialFor(driverName)),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.driverHomeGreeting(driverName),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  context.l10n.driverHomeSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onProfileTap,
            icon: const Icon(Icons.person_outline),
            tooltip: context.l10n.accountAction,
          ),
        ],
      ),
    );
  }

  String _initialFor(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return '?';
    }
    return trimmed.substring(0, 1).toUpperCase();
  }
}

class _DriverAvailabilityCard extends StatelessWidget {
  const _DriverAvailabilityCard();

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
                context.l10n.driverAvailabilityTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    state.isOnline
                        ? context.l10n.driverOnlineStatus
                        : context.l10n.driverOfflineStatus,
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
                    _driverStatusFailureMessage(
                      context,
                      state.failureReason,
                    ),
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
                  context.l10n.noActiveTripTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  context.l10n.noActiveTripMessage,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: context.l10n.viewIncomingRequestsCta,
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

        final action = _TripAction.fromTrip(context, trip);
        return AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.currentTripTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                context.l10n.tripClientLabel(trip.clientId),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                context.l10n.tripPickupLabel(_formatLatLng(trip.pickup)),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                context.l10n.tripDestinationLabel(
                  _formatLatLng(trip.destination),
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                children: [
                  _TripPill(
                    label: context.l10n.tripStatusLabel,
                    value: _labelForStatus(context, trip.status),
                  ),
                  _TripPill(
                    label: context.l10n.tripFareLabel,
                    value: context.l10n.priceValue(
                      formatCurrency(context, trip.estimatedPrice),
                    ),
                    valueStyle: Theme.of(context).textTheme.priceLarge,
                  ),
                  _TripPill(
                    label: context.l10n.tripDistanceLabel,
                    value: context.l10n.distanceValue(
                      formatDecimal(context, trip.distanceKm, 1),
                    ),
                    valueStyle: Theme.of(context).textTheme.distanceSecondary,
                  ),
                  _TripPill(
                    label: context.l10n.tripEtaLabel,
                    value: context.l10n.durationMinutesValue(
                      formatDecimal(
                        context,
                        trip.durationMinutes.toDouble(),
                        0,
                      ),
                    ),
                    valueStyle: Theme.of(context).textTheme.etaPrimary,
                  ),
                ],
              ),
              if (state.status == DriverTripStatus.failure)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(
                    _driverTripFailureMessage(context, state.failureReason),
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
                label: context.l10n.openTripDetailsCta,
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

  String _labelForStatus(BuildContext context, TripStatus status) {
    final l10n = context.l10n;
    switch (status) {
      case TripStatus.requested:
        return l10n.tripStatusRequested;
      case TripStatus.accepted:
        return l10n.tripStatusAccepted;
      case TripStatus.arrived:
        return l10n.tripStatusArrived;
      case TripStatus.started:
        return l10n.tripStatusInProgress;
      case TripStatus.completed:
        return l10n.tripStatusCompleted;
      case TripStatus.cancelled:
        return l10n.tripStatusCancelled;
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

  static _TripAction? fromTrip(BuildContext context, Trip trip) {
    final l10n = context.l10n;
    switch (trip.status) {
      case TripStatus.requested:
        return _TripAction(
          label: l10n.acceptTripCta,
          nextStatus: TripStatus.accepted,
        );
      case TripStatus.accepted:
        return _TripAction(
          label: l10n.markArrivalCta,
          nextStatus: TripStatus.arrived,
        );
      case TripStatus.arrived:
        return _TripAction(
          label: l10n.startTripCta,
          nextStatus: TripStatus.started,
        );
      case TripStatus.started:
        return _TripAction(
          label: l10n.endTripCta,
          nextStatus: TripStatus.completed,
        );
      case TripStatus.completed:
      case TripStatus.cancelled:
        return null;
    }
  }
}

String _locationFailureMessage(
  BuildContext context,
  LocationPermissionFailureReason? reason,
) {
  final l10n = context.l10n;
  switch (reason ?? LocationPermissionFailureReason.checkFailed) {
    case LocationPermissionFailureReason.checkFailed:
      return l10n.locationPermissionCheckFailed;
    case LocationPermissionFailureReason.requestFailed:
      return l10n.locationPermissionRequestFailed;
    case LocationPermissionFailureReason.openSettingsFailed:
      return l10n.locationPermissionOpenSettingsFailed;
  }
}

String _driverStatusFailureMessage(
  BuildContext context,
  DriverStatusFailureReason? reason,
) {
  final l10n = context.l10n;
  switch (reason ?? DriverStatusFailureReason.updateFailed) {
    case DriverStatusFailureReason.watchFailed:
      return l10n.driverAvailabilityWatchFailed;
    case DriverStatusFailureReason.updateFailed:
      return l10n.driverAvailabilityUpdateFailed;
  }
}

String _driverTripFailureMessage(
  BuildContext context,
  DriverTripFailureReason? reason,
) {
  final l10n = context.l10n;
  switch (reason ?? DriverTripFailureReason.updateFailed) {
    case DriverTripFailureReason.watchFailed:
      return l10n.driverTripWatchFailed;
    case DriverTripFailureReason.updateFailed:
      return l10n.driverTripUpdateFailed;
  }
}

Future<void> _openAccountSheet(
  BuildContext context,
  String driverName,
) async {
  await AppAccountSheet.show(
    context: context,
    userName: driverName,
    onSignOut: () => _confirmSignOut(context),
  );
}

Future<void> _confirmSignOut(BuildContext context) async {
  final l10n = context.l10n;
  final shouldSignOut = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.logoutConfirmTitle),
      content: Text(l10n.logoutConfirmMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancelAction),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.logoutAction),
        ),
      ],
    ),
  );

  if (shouldSignOut != true) {
    return;
  }

  log('DriverHomePage: signing out.', name: 'DriverHomePage');
  try {
    await serviceLocator<SignOutUseCase>().execute();
    if (!context.mounted) {
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => false,
      arguments: AppRole.guest,
    );
  } catch (error) {
    log('DriverHomePage: sign-out failed.', name: 'DriverHomePage', error: error);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.logoutFailedMessage)),
    );
  }
}
