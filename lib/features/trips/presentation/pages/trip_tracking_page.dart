import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/config/build_config.dart';
import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/map_availability_messages.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/motion.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/theme/typography.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_loading_indicator.dart';
import '../../../drivers/domain/entities/driver.dart';
import '../../../drivers/domain/entities/driver_live_location.dart';
import '../../../drivers/domain/usecases/watch_driver_live_location.dart';
import '../../../map/domain/use_cases/get_map_availability.dart';
import '../../../map/presentation/bloc/map_availability_cubit.dart';
import '../../../map/presentation/bloc/map_availability_state.dart';
import '../../../map/presentation/styles/map_style.dart';
import '../../../map/presentation/styles/map_visual_style.dart';
import '../../../map/presentation/widgets/map_overlay.dart';
import '../../../map/presentation/widgets/map_view.dart';
import '../../domain/entities/trip.dart';
import '../../domain/usecases/share_trip_eta.dart';
import '../bloc/trip_bloc.dart';
import '../bloc/trip_event.dart';
import '../bloc/trip_failure_reason.dart';
import '../bloc/trip_state.dart';
import '../widgets/trip_eta_countdown.dart';
import '../widgets/trip_safety_sheet.dart';
import 'payment_summary_page.dart';

class TripTrackingPage extends StatelessWidget {
  const TripTrackingPage({
    super.key,
    required this.driver,
    required this.clientName,
  });

  final Driver driver;
  final String clientName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MapAvailabilityCubit(
        useCase: serviceLocator<GetMapAvailabilityUseCase>(),
      )..loadAvailability(),
      child: _TripTrackingView(
        driver: driver,
        clientName: clientName,
      ),
    );
  }
}

class _TripTrackingView extends StatefulWidget {
  const _TripTrackingView({
    required this.driver,
    required this.clientName,
  });

  final Driver driver;
  final String clientName;

  @override
  State<_TripTrackingView> createState() => _TripTrackingViewState();
}

class _TripTrackingViewState extends State<_TripTrackingView>
    with SingleTickerProviderStateMixin {
  StreamSubscription<TripState>? _tripSubscription;
  StreamSubscription<DriverLiveLocation>? _driverLocationSubscription;
  GoogleMapController? _mapController;
  Trip? _activeTrip;
  bool _hasNavigatedToPayment = false;
  LatLng? _driverPosition;
  LatLng? _driverAnimationStart;
  LatLng? _driverAnimationEnd;
  double _driverHeading = 0;
  double _driverHeadingStart = 0;
  double _driverHeadingEnd = 0;
  late final AnimationController _driverAnimationController;

  @override
  void initState() {
    super.initState();
    _driverAnimationController = AnimationController(
      vsync: this,
      duration: AppMotion.fast,
    )..addListener(_onDriverAnimationTick);

    _tripSubscription = context.read<TripBloc>().stream.listen(
          _onTripStateUpdate,
          onError: (error, stackTrace) {
            log(
              'TripTrackingPage: trip stream failed.',
              name: 'TripTrackingPage',
              error: error,
              stackTrace: stackTrace,
            );
          },
        );

    _driverLocationSubscription = serviceLocator<WatchDriverLiveLocationUseCase>()
        .execute(widget.driver.id)
        .listen(
          _onDriverLocationUpdate,
          onError: (error, stackTrace) {
            log(
              'TripTrackingPage: live driver location failed.',
              name: 'TripTrackingPage',
              error: error,
              stackTrace: stackTrace,
            );
          },
        );
  }

  @override
  void dispose() {
    _tripSubscription?.cancel();
    _driverLocationSubscription?.cancel();
    _driverAnimationController
      ..removeListener(_onDriverAnimationTick)
      ..dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _onTripStateUpdate(TripState state) {
    final trip = state.activeTrip;
    if (trip == null || trip == _activeTrip) {
      return;
    }
    log(
      'TripTrackingPage: active trip updated tripId=${trip.id}.',
      name: 'TripTrackingPage',
    );
    setState(() {
      _activeTrip = trip;
    });
  }

  void _onDriverLocationUpdate(DriverLiveLocation location) {
    log(
      'TripTrackingPage: live location update for ${location.driverId}. '
      'Lat=${location.latitude}, Lng=${location.longitude}',
      name: 'TripTrackingPage',
    );
    final target = LatLng(location.latitude, location.longitude);
    if (_driverPosition == null) {
      setState(() {
        _driverPosition = target;
        _driverHeading = location.heading;
      });
      return;
    }

    _driverAnimationStart = _driverPosition;
    _driverAnimationEnd = target;
    _driverHeadingStart = _driverHeading;
    _driverHeadingEnd = location.heading;
    _driverAnimationController.forward(from: 0);
  }

  void _onDriverAnimationTick() {
    final start = _driverAnimationStart;
    final end = _driverAnimationEnd;
    if (start == null || end == null) {
      return;
    }
    final progress = AppMotion.standard.transform(
      _driverAnimationController.value,
    );
    setState(() {
      _driverPosition = LatLng(
        _lerp(start.latitude, end.latitude, progress),
        _lerp(start.longitude, end.longitude, progress),
      );
      _driverHeading = _lerp(_driverHeadingStart, _driverHeadingEnd, progress);
    });
  }

  double _lerp(double start, double end, double t) {
    return start + (end - start) * t;
  }

  Future<void> _openExternalNavigation(Trip trip) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&origin=${trip.pickup.latitude},${trip.pickup.longitude}'
      '&destination=${trip.destination.latitude},${trip.destination.longitude}'
      '&travelmode=driving',
    );
    log('TripTrackingPage: opening external navigation.',
        name: 'TripTrackingPage');
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched) {
      log(
        'TripTrackingPage: failed to launch Google Maps.',
        name: 'TripTrackingPage',
      );
    }
  }

  Future<void> _shareTripEta(BuildContext context, Trip trip) async {
    final l10n = context.l10n;
    final etaValue = l10n.durationMinutesValue(trip.durationMinutes);
    log('TripTrackingPage: sharing ETA for tripId=${trip.id}.',
        name: 'TripTrackingPage');
    try {
      await serviceLocator<ShareTripEtaUseCase>().execute(
        ShareTripEtaRequest(
          tripId: trip.id,
          driverName: widget.driver.name,
          clientName: widget.clientName,
          etaValue: etaValue,
          subject: l10n.shareEtaSubject,
          title: l10n.shareEtaTitle,
          driverLabel: l10n.shareEtaDriverLabel,
          clientLabel: l10n.shareEtaClientLabel,
          etaLabel: l10n.shareEtaEtaLabel,
          footerLabel: l10n.shareEtaFooterLabel,
          appName: l10n.appTitle,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'TripTrackingPage: failed to share ETA for tripId=${trip.id}.',
        name: 'TripTrackingPage',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void _openSafetySheet(BuildContext context) {
    TripSafetySheet.show(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<TripBloc, TripState>(
        listener: (context, state) {
          final completedTrip = state.completedTrip;
          if (completedTrip == null || _hasNavigatedToPayment) {
            return;
          }
          final tripBloc = context.read<TripBloc>();
          _hasNavigatedToPayment = true;
          log(
            'TripTrackingPage: routing to payment for tripId=${completedTrip.id}.',
            name: 'TripTrackingPage',
          );
          Navigator.of(context)
              .pushNamed(
                AppRoutes.paymentSummary,
                arguments: PaymentSummaryArguments(trip: completedTrip),
              )
              .whenComplete(
                () {
                  if (!mounted) {
                    return;
                  }
                  tripBloc.add(const TripCompletionHandled());
                },
              );
        },
        builder: (context, state) {
          return Stack(
            children: [
              _buildMapLayer(state),
              MapOverlay(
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
                          context.l10n.tripTrackingTitle,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _TripStatusCard(
                      driver: widget.driver,
                      clientName: widget.clientName,
                      state: state,
                    ),
                    const Spacer(),
                    _TripTrackingActions(
                      tripId: state.activeTrip?.id ?? _activeTrip?.id,
                      state: state,
                      onOpenChat: (tripId) {
                        Navigator.of(context).pushNamed(
                          AppRoutes.chat,
                          arguments: tripId,
                        );
                      },
                      onShareEta: (trip) => _shareTripEta(context, trip),
                      onOpenSafety: () => _openSafetySheet(context),
                      onOpenExternalNavigation: state.activeTrip == null
                          ? null
                          : () => _openExternalNavigation(state.activeTrip!),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMapLayer(TripState state) {
    return BlocBuilder<MapAvailabilityCubit, MapAvailabilityState>(
      builder: (context, availabilityState) {
        if (!BuildConfig.enableGoogleMaps) {
          return _MapUnavailable(
            message: context.l10n.mapDisabledTrackingMessage,
          );
        }

        if (availabilityState.status == MapAvailabilityStatus.loading) {
          return const Center(child: AppLoadingIndicator());
        }

        if (availabilityState.status == MapAvailabilityStatus.unavailable) {
          return _MapUnavailable(
            message: mapAvailabilityMessage(
              context,
              availabilityState.reason,
            ),
          );
        }

        if (state.status == TripStateStatus.loading && state.activeTrip == null) {
          return const Center(child: AppLoadingIndicator());
        }

        final trip = state.activeTrip ?? _activeTrip;
        if (trip == null) {
          return _MapUnavailable(
            message: context.l10n.tripDataUnavailableMessage,
          );
        }

        final markers = <Marker>{
          MapVisualStyle.pickupMarker(
            position: LatLng(trip.pickup.latitude, trip.pickup.longitude),
            label: context.l10n.pickupLabel,
          ),
          MapVisualStyle.destinationMarker(
            position: LatLng(
              trip.destination.latitude,
              trip.destination.longitude,
            ),
            label: context.l10n.destinationLabel,
          ),
        };

        if (_driverPosition != null) {
          markers.add(
            MapVisualStyle.driverMarker(
              id: 'driver-${widget.driver.id}',
              position: _driverPosition!,
              label: widget.driver.name,
              rotation: _driverHeading,
              anchor: const Offset(0.5, 0.5),
              isHighlighted: true,
            ),
          );
        }

        final polylines = state.polyline == null
            ? <Polyline>{}
            : {
                MapVisualStyle.routePolyline(
                  context: context,
                  points: state.polyline!,
                ),
              };

        return MapView(
          cameraPosition: CameraPosition(
            target: LatLng(trip.pickup.latitude, trip.pickup.longitude),
            zoom: 13,
          ),
          markers: markers,
          polylines: polylines,
          onMapCreated: (controller) {
            _mapController = controller;
            log('TripTrackingPage: map ready.', name: 'TripTrackingPage');
          },
          mapStyle: MapStyle.premium,
        );
      },
    );
  }
}

class _TripStatusCard extends StatelessWidget {
  const _TripStatusCard({
    required this.driver,
    required this.clientName,
    required this.state,
  });

  final Driver driver;
  final String clientName;
  final TripState state;

  @override
  Widget build(BuildContext context) {
    final trip = state.activeTrip;
    if (state.status == TripStateStatus.failure &&
        state.failureReason != null) {
      return AppBanner(
        title: context.l10n.tripUpdateFailedTitle,
        message: _tripFailureMessage(context, state.failureReason),
        variant: AppBannerVariant.error,
      );
    }

    if (trip == null) {
      return AppCard(
        margin: EdgeInsets.zero,
        child: Text(context.l10n.waitingForTripDetailsMessage),
      );
    }

    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.driverLabel(driver.name),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          TripEtaCountdown(trip: trip),
          const SizedBox(height: AppSpacing.sm),
          Text(context.l10n.tripClientLabel(clientName)),
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.l10n.vehicleLabel(
              driver.vehicleModel,
              driver.vehiclePlate,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(context.l10n.tripStatusLabelValue(
            _statusLabel(context, trip.status),
          )),
          const SizedBox(height: AppSpacing.xs),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: context.l10n.tripDistanceLabel,
                  style: textTheme.bodyMedium,
                ),
                TextSpan(
                  text: context.l10n.distanceValue(
                    formatDecimal(context, trip.distanceKm, 2),
                  ),
                  style: textTheme.distanceSecondary,
                ),
                TextSpan(text: ' • ', style: textTheme.bodyMedium),
                TextSpan(
                  text: context.l10n.durationMinutesValue(
                    formatDecimal(
                      context,
                      trip.durationMinutes.toDouble(),
                      0,
                    ),
                  ),
                  style: textTheme.etaPrimary,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.l10n.tripFareValue(
              formatCurrency(context, trip.estimatedPrice),
            ),
            style: textTheme.priceLarge,
          ),
        ],
      ),
    );
  }
}

class _TripTrackingActions extends StatelessWidget {
  const _TripTrackingActions({
    required this.tripId,
    required this.state,
    required this.onOpenChat,
    required this.onShareEta,
    required this.onOpenSafety,
    required this.onOpenExternalNavigation,
  });

  final String? tripId;
  final TripState state;
  final ValueChanged<String> onOpenChat;
  final ValueChanged<Trip> onShareEta;
  final VoidCallback onOpenSafety;
  final VoidCallback? onOpenExternalNavigation;

  @override
  Widget build(BuildContext context) {
    final trip = state.activeTrip;
    final isCancellable = trip != null &&
        (trip.status == TripStatus.requested ||
            trip.status == TripStatus.accepted);

    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            label: context.l10n.chatTitle,
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
            onPressed: tripId == null ? null : () => onOpenChat(tripId!),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: context.l10n.shareEtaCta,
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
            onPressed: trip == null ? null : () => onShareEta(trip),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: context.l10n.safetyEmergencyCta,
            variant: AppButtonVariant.danger,
            isFullWidth: true,
            onPressed: onOpenSafety,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: context.l10n.openInGoogleMapsCta,
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
            onPressed: onOpenExternalNavigation,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: context.l10n.cancelTripCta,
            variant: AppButtonVariant.danger,
            isFullWidth: true,
            onPressed: isCancellable
                ? () {
                    debugPrint(
                      'TripTrackingPage: cancelling tripId=${trip.id}.',
                    );
                    context.read<TripBloc>().add(TripCancelled(trip.id));
                  }
                : null,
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
          title: context.l10n.mapUnavailableTitle,
          message: message,
          variant: AppBannerVariant.warning,
        ),
      ),
    );
  }
}

String _tripFailureMessage(
  BuildContext context,
  TripFailureReason? reason,
) {
  final l10n = context.l10n;
  switch (reason ?? TripFailureReason.watchFailed) {
    case TripFailureReason.estimateFailed:
      return l10n.tripEstimateFailedMessage;
    case TripFailureReason.requestFailed:
      return l10n.tripRequestFailedMessage;
    case TripFailureReason.watchFailed:
      return l10n.tripWatchFailedMessage;
    case TripFailureReason.updateFailed:
      return l10n.tripUpdateFailedMessage;
  }
}

String _statusLabel(BuildContext context, TripStatus status) {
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
