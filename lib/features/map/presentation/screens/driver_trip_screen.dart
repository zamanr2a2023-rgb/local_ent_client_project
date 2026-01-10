import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_bottom_sheet.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_map_overlay.dart';
import '../../../../app/widgets/app_select_field.dart';
import '../../../../app/widgets/app_text_field.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../../auth/presentation/bloc/session_state.dart';
import '../../../profiles/domain/use_cases/fetch_driver_profile.dart';
import '../../../trips/domain/entities/driver_response.dart';
import '../../../trips/domain/entities/driver_cancellation_reason.dart';
import '../../../trips/domain/entities/extension_request_status.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_status.dart';
import '../../../trips/domain/use_cases/driver_respond_to_trip.dart';
import '../../../trips/domain/use_cases/cancel_trip_by_driver.dart';
import '../../../trips/domain/use_cases/can_mark_no_show.dart';
import '../../../trips/domain/use_cases/mark_trip_no_show.dart';
import '../../../trips/domain/use_cases/respond_trip_extension.dart';
import '../../../trips/domain/use_cases/trip_no_show_exceptions.dart';
import '../../../trips/domain/use_cases/trip_cancellation_exceptions.dart';
import '../../../trips/domain/use_cases/update_trip_status.dart';
import '../../../trips/domain/use_cases/watch_driver_inbox.dart';
import '../../../trips/domain/use_cases/watch_trip.dart';
import '../../../trips/presentation/tokens/trip_status_presentation.dart';
import '../../../trips/presentation/widgets/trip_tracking_card.dart';
import '../../../trips/presentation/widgets/trip_status_timeline.dart';
import '../widgets/map_surface.dart';

class DriverTripScreen extends StatelessWidget {
  const DriverTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DriverTripCubit(
        watchDriverInboxUseCase: serviceLocator<WatchDriverInboxUseCase>(),
        driverRespondToTripUseCase:
            serviceLocator<DriverRespondToTripUseCase>(),
        fetchDriverProfileUseCase: serviceLocator<FetchDriverProfileUseCase>(),
        watchTripUseCase: serviceLocator<WatchTripUseCase>(),
        updateTripStatusUseCase: serviceLocator<UpdateTripStatusUseCase>(),
        cancelTripByDriverUseCase: serviceLocator<CancelTripByDriverUseCase>(),
        canMarkNoShowUseCase: serviceLocator<CanMarkNoShowUseCase>(),
        markTripNoShowUseCase: serviceLocator<MarkTripNoShowUseCase>(),
        respondTripExtensionUseCase:
            serviceLocator<RespondTripExtensionUseCase>(),
      ),
      child: const _DriverTripView(),
    );
  }
}

class _DriverTripView extends StatefulWidget {
  const _DriverTripView();

  @override
  State<_DriverTripView> createState() => _DriverTripViewState();
}

class _DriverTripViewState extends State<_DriverTripView> {
  static const CameraPosition _defaultCamera = CameraPosition(
    target: LatLng(38.7223, -9.1393),
    zoom: 12,
  );
  static const TripStatusPresentationTokens _tripStatusPresentationTokens =
      TripStatusPresentationTokens();

  @override
  void initState() {
    super.initState();
    final sessionState = context.read<SessionBloc>().state;
    if (sessionState is SessionAuthenticated) {
      context.read<DriverTripCubit>().start(driverId: sessionState.profile.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverTripCubit, DriverTripState>(
      builder: (context, state) {
        final routePreview = _buildRoutePreview(
          context,
          state.activeTrip,
          state.trips,
        );
        final polylines = _buildPolylines(context, state.activeTrip);
        return MapSurface(
          cameraPosition: _defaultCamera,
          polylines: polylines,
          routePreview: routePreview,
          overlay: AppMapOverlay(
            maxHeightFactor: 0.35,
            child: _DriverTripOverlay(
              title: _overlayTitle(context, state),
              collapsedMessage: _overlayMessage(context, state),
              expandedContent: _overlayContent(context, state),
            ),
          ),
        );
      },
    );
  }

  String _overlayTitle(BuildContext context, DriverTripState state) {
    final l10n = context.l10n;
    switch (state.status) {
      case DriverTripStatus.loading:
        return l10n.loadingTripsTitle;
      case DriverTripStatus.error:
        return l10n.errorTripsTitle;
      case DriverTripStatus.empty:
        return l10n.emptyIncomingTripsTitle;
      case DriverTripStatus.inbox:
        return l10n.driverIncomingTripsTitle;
      case DriverTripStatus.activeTrip:
        return l10n.driverNavigateToPickupTitle;
    }
  }

  String _overlayMessage(BuildContext context, DriverTripState state) {
    final l10n = context.l10n;
    switch (state.status) {
      case DriverTripStatus.loading:
        return l10n.loadingTripsMessage;
      case DriverTripStatus.error:
        return l10n.errorTripsMessage;
      case DriverTripStatus.empty:
        return l10n.emptyIncomingTripsMessage;
      case DriverTripStatus.inbox:
        return l10n.driverIncomingTripsCount(state.trips.length);
      case DriverTripStatus.activeTrip:
        return state.activeTrip == null
            ? l10n.loadingTripsMessage
            : _statusLabel(context, state.activeTrip!.status);
    }
  }

  Widget _overlayContent(BuildContext context, DriverTripState state) {
    final l10n = context.l10n;
    switch (state.status) {
      case DriverTripStatus.loading:
        return AppStateView(
          variant: AppStateViewVariant.loading,
          title: l10n.loadingTripsTitle,
          message: l10n.loadingTripsMessage,
        );
      case DriverTripStatus.error:
        return AppStateView(
          variant: AppStateViewVariant.error,
          title: l10n.errorTripsTitle,
          message: l10n.errorTripsMessage,
          action: AppButton(
            label: l10n.retryAction,
            onPressed: state.driverId == null
                ? null
                : () => context.read<DriverTripCubit>().start(
                    driverId: state.driverId!,
                  ),
            variant: AppButtonVariant.secondary,
          ),
        );
      case DriverTripStatus.empty:
        return AppStateView(
          variant: AppStateViewVariant.empty,
          title: l10n.emptyIncomingTripsTitle,
          message: l10n.emptyIncomingTripsMessage,
        );
      case DriverTripStatus.inbox:
        return Padding(
          padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.driverIncomingTripsTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: AppSpacingSemantics.gapStack),
              ...state.trips.map(
                (trip) => Padding(
                  padding: EdgeInsets.only(bottom: AppSpacingSemantics.gapStack),
                  child: _TripRequestCard(trip: trip),
                ),
              ),
            ],
          ),
        );
      case DriverTripStatus.activeTrip:
        final activeTrip = state.activeTrip;
        if (activeTrip == null) {
          return AppStateView(
            variant: AppStateViewVariant.loading,
            title: l10n.loadingTripsTitle,
            message: l10n.loadingTripsMessage,
          );
        }
        final statusPresentation =
            _tripStatusPresentationTokens.resolve(activeTrip.status);
        final statusLabel = statusPresentation.localizedLabel(l10n);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppBanner(
              title: statusLabel,
              message: l10n.tripStatusLabelValue(statusLabel),
              tone: statusPresentation.tone,
            ),
            SizedBox(height: AppSpacingSemantics.gapStack),
            TripTrackingCard(
              title: l10n.driverNavigateToPickupTitle,
              statusLabel: l10n.tripStatusLabel,
              statusValue: statusLabel,
              timeline: TripStatusTimeline(
                items: _tripStatusPresentationTokens.timeline(activeTrip.status),
              ),
              details: [
                TripTrackingDetail(
                  label: l10n.pickupLabel,
                  value: _coordinateLabel(context, activeTrip.pickup),
                ),
                TripTrackingDetail(
                  label: l10n.destinationLabel,
                  value: _coordinateLabel(context, activeTrip.dropoff),
                ),
                ..._buildMetricDetails(context, activeTrip),
              ],
              footer: _buildActiveTripFooter(context, state, activeTrip),
            ),
          ],
        );
    }
  }

  MapSurfaceRoutePreview _buildRoutePreview(
    BuildContext context,
    Trip? activeTrip,
    List<Trip> trips,
  ) {
    final l10n = context.l10n;
    final trip = activeTrip ?? (trips.isNotEmpty ? trips.first : null);
    final pickup =
        trip?.pickup ?? const GeoPoint(latitude: 38.7223, longitude: -9.1393);
    final destination =
        trip?.dropoff ?? const GeoPoint(latitude: 38.7369, longitude: -9.1427);
    return MapSurfaceRoutePreview(
      pickupTitle: l10n.pickupLabel,
      pickupValue: _coordinateLabel(context, pickup),
      destinationTitle: l10n.destinationLabel,
      destinationValue: _coordinateLabel(context, destination),
      etaTitle: l10n.tripEtaLabel,
      etaValue: l10n.durationMinutesValue(10),
      pathPoints: const [
        Offset(0.15, 0.2),
        Offset(0.4, 0.35),
        Offset(0.65, 0.6),
        Offset(0.85, 0.78),
      ],
    );
  }

  String _coordinateLabel(BuildContext context, GeoPoint point) {
    final latitude = formatDecimal(context, point.latitude, 4);
    final longitude = formatDecimal(context, point.longitude, 4);
    return '$latitude, $longitude';
  }

  Set<Polyline> _buildPolylines(BuildContext context, Trip? trip) {
    if (trip == null || trip.routePoints.length < 2) {
      return const {};
    }
    final points = trip.routePoints
        .map((point) => LatLng(point.latitude, point.longitude))
        .toList(growable: false);
    return {
      Polyline(
        polylineId: const PolylineId('trip-route'),
        color: Theme.of(context).colorScheme.primary,
        width: 4,
        points: points,
      ),
    };
  }

  String _statusLabel(BuildContext context, TripStatus status) {
    final presentation = _tripStatusPresentationTokens.resolve(status);
    return presentation.localizedLabel(context.l10n);
  }

  Widget _buildActiveTripFooter(
    BuildContext context,
    DriverTripState state,
    Trip trip,
  ) {
    final cubit = context.read<DriverTripCubit>();
    final List<Widget> items = [];
    if (state.tripUpdateFailed) {
      items.add(
        Text(
          context.l10n.driverTripUpdateFailed,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.error,
          ),
        ),
      );
      items.add(SizedBox(height: AppSpacingSemantics.gapInline));
    }
    if (state.cancelFailed) {
      items.add(
        Text(
          context.l10n.driverCancelTripFailedMessage,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.error,
          ),
        ),
      );
      items.add(SizedBox(height: AppSpacingSemantics.gapInline));
    }
    if (state.noShowFailed) {
      items.add(
        Text(
          context.l10n.driverNoShowFailedMessage,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.error,
          ),
        ),
      );
      items.add(SizedBox(height: AppSpacingSemantics.gapInline));
    }
    final extensionContent = _buildExtensionFooter(context, trip, cubit);
    if (extensionContent != null) {
      items.add(extensionContent);
      items.add(SizedBox(height: AppSpacingSemantics.gapInline));
    }
    final action = _activeTripAction(
      context,
      trip,
      cubit,
      canMarkNoShow: state.canMarkNoShow,
      isMarkingNoShow: state.isMarkingNoShow,
    );
    if (action != null) {
      items.add(action);
    }
    final cancelAction = _buildCancelAction(context, state, trip);
    if (cancelAction != null) {
      if (action != null) {
        items.add(SizedBox(height: AppSpacingSemantics.gapInline));
      }
      items.add(cancelAction);
    }
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items,
    );
  }

  Future<void> _showDriverCancelSheet(
    BuildContext context,
    DriverTripState state,
    Trip trip,
  ) async {
    final reasons = _buildCancelReasons(context);
    final payload = await AppBottomSheet.show<_DriverCancelPayload>(
      context: context,
      title: context.l10n.driverCancelTripTitle,
      subtitle: context.l10n.driverCancelTripSubtitle,
      child: _DriverCancelSheet(reasons: reasons),
    );
    if (!context.mounted || payload == null) {
      return;
    }
    final driverId = state.driverId ?? trip.driverId;
    if (driverId == null) {
      return;
    }
    context.read<DriverTripCubit>().cancelTrip(
      tripId: trip.id,
      driverId: driverId,
      reason: payload.reason,
      note: payload.note,
    );
  }

  List<_DriverCancelReasonOption> _buildCancelReasons(BuildContext context) {
    final l10n = context.l10n;
    return [
      _DriverCancelReasonOption(
        reason: DriverCancellationReason.vehicleIssue,
        label: l10n.driverCancelReasonVehicleIssue,
      ),
      _DriverCancelReasonOption(
        reason: DriverCancellationReason.unsafeConditions,
        label: l10n.driverCancelReasonUnsafeConditions,
      ),
      _DriverCancelReasonOption(
        reason: DriverCancellationReason.delayedTooLong,
        label: l10n.driverCancelReasonDelayedTooLong,
      ),
      _DriverCancelReasonOption(
        reason: DriverCancellationReason.other,
        label: l10n.driverCancelReasonOther,
      ),
    ];
  }

  Widget? _buildCancelAction(
    BuildContext context,
    DriverTripState state,
    Trip trip,
  ) {
    if (!_canCancelTrip(trip.status)) {
      return null;
    }
    return AppButton(
      label: context.l10n.driverCancelTripCta,
      isFullWidth: true,
      isLoading: state.isCancelling,
      variant: AppButtonVariant.danger,
      onPressed: state.isCancelling
          ? null
          : () => _showDriverCancelSheet(context, state, trip),
    );
  }

  bool _canCancelTrip(TripStatus status) {
    return status == TripStatus.assigned ||
        status == TripStatus.accepted ||
        status == TripStatus.enRoute ||
        status == TripStatus.arrived;
  }

  Widget? _buildExtensionFooter(
    BuildContext context,
    Trip trip,
    DriverTripCubit cubit,
  ) {
    final l10n = context.l10n;
    switch (trip.extensionStatus) {
      case ExtensionRequestStatus.requested:
        return Row(
          children: [
            Expanded(
              child: AppButton(
                label: l10n.extensionAcceptCta,
                onPressed: () => cubit.respondToExtension(trip.id, true),
                isFullWidth: true,
              ),
            ),
            SizedBox(width: AppSpacingSemantics.gapInline),
            Expanded(
              child: AppButton(
                label: l10n.extensionDeclineCta,
                onPressed: () => cubit.respondToExtension(trip.id, false),
                isFullWidth: true,
                variant: AppButtonVariant.secondary,
              ),
            ),
          ],
        );
      case ExtensionRequestStatus.accepted:
        return Text(
          l10n.extensionRequestAcceptedMessage,
          style: Theme.of(context).textTheme.bodySmall,
        );
      case ExtensionRequestStatus.declined:
        return Text(
          l10n.extensionRequestDeclinedMessage,
          style: Theme.of(context).textTheme.bodySmall,
        );
      case ExtensionRequestStatus.expired:
        return Text(
          l10n.extensionRequestExpiredMessage,
          style: Theme.of(context).textTheme.bodySmall,
        );
      case ExtensionRequestStatus.none:
        return null;
    }
  }

  List<TripTrackingDetail> _buildMetricDetails(
    BuildContext context,
    Trip trip,
  ) {
    final l10n = context.l10n;
    final durationMinutes = (trip.tripDurationSeconds / 60).floor();
    final distanceKm = trip.tripDistanceMeters / 1000;
    final formattedDistance = formatDecimal(context, distanceKm, 1);
    return [
      TripTrackingDetail(
        label: l10n.tripWaitingLabel,
        value: l10n.durationMinutesValue(trip.waitingMinutes),
      ),
      TripTrackingDetail(
        label: l10n.tripDurationLabel,
        value: l10n.durationMinutesValue(durationMinutes),
      ),
      TripTrackingDetail(
        label: l10n.tripDistanceLabel,
        value: l10n.distanceValue(formattedDistance),
      ),
    ];
  }

  Widget? _activeTripAction(
    BuildContext context,
    Trip trip,
    DriverTripCubit cubit, {
    required bool canMarkNoShow,
    required bool isMarkingNoShow,
  }) {
    final l10n = context.l10n;
    switch (trip.status) {
      case TripStatus.accepted:
        return AppButton(
          label: l10n.driverMarkEnRouteCta,
          onPressed: () => cubit.updateTripStatus(TripStatus.enRoute),
          isFullWidth: true,
        );
      case TripStatus.enRoute:
        return AppButton(
          label: l10n.driverMarkArrivedCta,
          onPressed: () => cubit.updateTripStatus(TripStatus.arrived),
          isFullWidth: true,
        );
      case TripStatus.arrived:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButton(
              label: l10n.driverStartTripCta,
              onPressed: () => cubit.updateTripStatus(TripStatus.inTrip),
              isFullWidth: true,
            ),
            if (canMarkNoShow) ...[
              SizedBox(height: AppSpacingSemantics.gapInline),
              AppButton(
                label: l10n.driverMarkNoShowCta,
                onPressed: () => cubit.markNoShow(),
                isFullWidth: true,
                variant: AppButtonVariant.danger,
                isLoading: isMarkingNoShow,
              ),
            ],
          ],
        );
      case TripStatus.inTrip:
        return AppButton(
          label: l10n.driverArriveDestinationCta,
          onPressed: () => cubit.updateTripStatus(TripStatus.atDestination),
          isFullWidth: true,
        );
      case TripStatus.atDestination:
        return AppButton(
          label: l10n.driverStartExtensionWindowCta,
          onPressed: () => cubit.updateTripStatus(TripStatus.extensionWindow),
          isFullWidth: true,
        );
      case TripStatus.extensionWindow:
        return AppButton(
          label: l10n.driverFinalizeTripCta,
          onPressed: () => cubit.updateTripStatus(TripStatus.finalized),
          isFullWidth: true,
        );
      default:
        return null;
    }
  }
}

class _DriverTripOverlay extends StatefulWidget {
  const _DriverTripOverlay({
    required this.title,
    required this.collapsedMessage,
    required this.expandedContent,
  });

  final String title;
  final String collapsedMessage;
  final Widget expandedContent;

  @override
  State<_DriverTripOverlay> createState() => _DriverTripOverlayState();
}

class _DriverTripOverlayState extends State<_DriverTripOverlay> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final actionLabel = _isExpanded ? l10n.collapseAction : l10n.expandAction;

    return Padding(
      padding: EdgeInsets.all(AppSpacingSemantics.gapStack),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton(
                onPressed: () {
                  debugPrint(
                    'DriverTripOverlay: toggling overlay to ${_isExpanded ? 'collapsed' : 'expanded'}.',
                  );
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
                child: Text(actionLabel),
              ),
            ],
          ),
          SizedBox(height: AppSpacingSemantics.gapInline),
          Expanded(
            child: AnimatedCrossFade(
              firstChild: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  widget.collapsedMessage,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              secondChild: SingleChildScrollView(
                child: widget.expandedContent,
              ),
              crossFadeState: _isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 200),
            ),
          ),
        ],
      ),
    );
  }
}

class _TripRequestCard extends StatelessWidget {
  const _TripRequestCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pickupLatitude = formatDecimal(context, trip.pickup.latitude, 4);
    final pickupLongitude = formatDecimal(context, trip.pickup.longitude, 4);
    final dropoffLatitude = formatDecimal(context, trip.dropoff.latitude, 4);
    final dropoffLongitude = formatDecimal(context, trip.dropoff.longitude, 4);

    return Container(
      padding: EdgeInsets.all(AppSpacingSemantics.gapStack),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.driverTripRequestTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          SizedBox(height: AppSpacingSemantics.gapCompact),
          Text(
            l10n.driverTripRequestRoute(
              pickupLatitude,
              pickupLongitude,
              dropoffLatitude,
              dropoffLongitude,
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          SizedBox(height: AppSpacingSemantics.gapInline),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l10n.ctaAcceptTrip,
                  onPressed: () => context
                      .read<DriverTripCubit>()
                      .respondToTrip(trip.id, DriverResponse.accept),
                  isFullWidth: true,
                ),
              ),
              SizedBox(width: AppSpacingSemantics.gapInline),
              Expanded(
                child: AppButton(
                  label: l10n.ctaDeclineTrip,
                  onPressed: () => context
                      .read<DriverTripCubit>()
                      .respondToTrip(trip.id, DriverResponse.decline),
                  isFullWidth: true,
                  variant: AppButtonVariant.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum DriverTripStatus { loading, empty, inbox, activeTrip, error }

class DriverTripState {
  const DriverTripState({
    required this.status,
    this.trips = const [],
    this.driverId,
    this.activeTrip,
    this.tripUpdateFailed = false,
    this.cancelFailed = false,
    this.noShowFailed = false,
    this.isCancelling = false,
    this.isMarkingNoShow = false,
    this.canMarkNoShow = false,
  });

  final DriverTripStatus status;
  final List<Trip> trips;
  final String? driverId;
  final Trip? activeTrip;
  final bool tripUpdateFailed;
  final bool cancelFailed;
  final bool noShowFailed;
  final bool isCancelling;
  final bool isMarkingNoShow;
  final bool canMarkNoShow;

  DriverTripState copyWith({
    DriverTripStatus? status,
    List<Trip>? trips,
    String? driverId,
    Trip? activeTrip,
    bool? tripUpdateFailed,
    bool? cancelFailed,
    bool? noShowFailed,
    bool? isCancelling,
    bool? isMarkingNoShow,
    bool? canMarkNoShow,
  }) {
    return DriverTripState(
      status: status ?? this.status,
      trips: trips ?? this.trips,
      driverId: driverId ?? this.driverId,
      activeTrip: activeTrip ?? this.activeTrip,
      tripUpdateFailed: tripUpdateFailed ?? this.tripUpdateFailed,
      cancelFailed: cancelFailed ?? this.cancelFailed,
      noShowFailed: noShowFailed ?? this.noShowFailed,
      isCancelling: isCancelling ?? this.isCancelling,
      isMarkingNoShow: isMarkingNoShow ?? this.isMarkingNoShow,
      canMarkNoShow: canMarkNoShow ?? this.canMarkNoShow,
    );
  }
}

class DriverTripCubit extends Cubit<DriverTripState> {
  DriverTripCubit({
    required WatchDriverInboxUseCase watchDriverInboxUseCase,
    required DriverRespondToTripUseCase driverRespondToTripUseCase,
    required FetchDriverProfileUseCase fetchDriverProfileUseCase,
    required WatchTripUseCase watchTripUseCase,
    required UpdateTripStatusUseCase updateTripStatusUseCase,
    required CancelTripByDriverUseCase cancelTripByDriverUseCase,
    required CanMarkNoShowUseCase canMarkNoShowUseCase,
    required MarkTripNoShowUseCase markTripNoShowUseCase,
    required RespondTripExtensionUseCase respondTripExtensionUseCase,
  }) : _watchDriverInboxUseCase = watchDriverInboxUseCase,
       _driverRespondToTripUseCase = driverRespondToTripUseCase,
       _fetchDriverProfileUseCase = fetchDriverProfileUseCase,
       _watchTripUseCase = watchTripUseCase,
       _updateTripStatusUseCase = updateTripStatusUseCase,
       _cancelTripByDriverUseCase = cancelTripByDriverUseCase,
       _canMarkNoShowUseCase = canMarkNoShowUseCase,
       _markTripNoShowUseCase = markTripNoShowUseCase,
       _respondTripExtensionUseCase = respondTripExtensionUseCase,
       super(const DriverTripState(status: DriverTripStatus.loading));

  final WatchDriverInboxUseCase _watchDriverInboxUseCase;
  final DriverRespondToTripUseCase _driverRespondToTripUseCase;
  final FetchDriverProfileUseCase _fetchDriverProfileUseCase;
  final WatchTripUseCase _watchTripUseCase;
  final UpdateTripStatusUseCase _updateTripStatusUseCase;
  final CancelTripByDriverUseCase _cancelTripByDriverUseCase;
  final CanMarkNoShowUseCase _canMarkNoShowUseCase;
  final MarkTripNoShowUseCase _markTripNoShowUseCase;
  final RespondTripExtensionUseCase _respondTripExtensionUseCase;
  StreamSubscription<List<Trip>>? _inboxSubscription;
  StreamSubscription<Trip>? _tripSubscription;

  Future<void> start({required String driverId}) async {
    log(
      'DriverTripCubit: starting inbox for driverId=$driverId.',
      name: 'DriverTripCubit',
    );
    emit(DriverTripState(status: DriverTripStatus.loading, driverId: driverId));
    await _inboxSubscription?.cancel();
    await _tripSubscription?.cancel();
    try {
      final profile = await _fetchDriverProfileUseCase.execute(driverId);
      final activeTripId = profile.activeTripId;
      if (activeTripId != null) {
        log(
          'DriverTripCubit: active trip detected tripId=$activeTripId.',
          name: 'DriverTripCubit',
        );
        await _watchActiveTrip(activeTripId, driverId);
        return;
      }
      await _watchInbox(driverId);
    } catch (error, stackTrace) {
      log(
        'DriverTripCubit: failed to load driver profile.',
        name: 'DriverTripCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(DriverTripState(status: DriverTripStatus.error, driverId: driverId));
    }
  }

  Future<void> _watchInbox(String driverId) async {
    await _inboxSubscription?.cancel();
    _inboxSubscription = _watchDriverInboxUseCase
        .execute(driverId)
        .listen(
          (trips) {
            if (trips.isEmpty) {
              emit(
                DriverTripState(
                  status: DriverTripStatus.empty,
                  driverId: driverId,
                ),
              );
              return;
            }
            emit(
              DriverTripState(
                status: DriverTripStatus.inbox,
                trips: trips,
                driverId: driverId,
              ),
            );
          },
          onError: (error, stackTrace) {
            log(
              'DriverTripCubit: inbox failed.',
              name: 'DriverTripCubit',
              error: error,
              stackTrace: stackTrace,
            );
            emit(
              DriverTripState(
                status: DriverTripStatus.error,
                driverId: driverId,
              ),
            );
          },
        );
  }

  Future<void> _watchActiveTrip(String tripId, String driverId) async {
    await _inboxSubscription?.cancel();
    await _tripSubscription?.cancel();
    emit(
      state.copyWith(
        status: DriverTripStatus.activeTrip,
        driverId: driverId,
        tripUpdateFailed: false,
        cancelFailed: false,
        noShowFailed: false,
        isCancelling: false,
        isMarkingNoShow: false,
        canMarkNoShow: false,
      ),
    );
    _tripSubscription = _watchTripUseCase
        .execute(tripId)
        .listen(
          (trip) async {
            final canMarkNoShow = await _canMarkNoShowUseCase.execute(trip);
            emit(
              state.copyWith(
                status: DriverTripStatus.activeTrip,
                activeTrip: trip,
                driverId: driverId,
                cancelFailed: false,
                noShowFailed: false,
                isCancelling: false,
                isMarkingNoShow: false,
                canMarkNoShow: canMarkNoShow,
              ),
            );
          },
          onError: (error, stackTrace) {
            log(
              'DriverTripCubit: active trip watch failed.',
              name: 'DriverTripCubit',
              error: error,
              stackTrace: stackTrace,
            );
            emit(
              state.copyWith(
                status: DriverTripStatus.error,
                driverId: driverId,
              ),
            );
          },
        );
  }

  Future<void> respondToTrip(String tripId, DriverResponse response) async {
    log(
      'DriverTripCubit: responding to tripId=$tripId response=${response.name}.',
      name: 'DriverTripCubit',
    );
    try {
      final trip = await _driverRespondToTripUseCase.execute(
        DriverRespondToTripRequest(tripId: tripId, response: response),
      );
      if (response == DriverResponse.accept) {
        final driverId = state.driverId ?? trip.driverId;
        if (driverId != null) {
          await _watchActiveTrip(trip.id, driverId);
        }
      }
    } catch (error, stackTrace) {
      log(
        'DriverTripCubit: failed to respond.',
        name: 'DriverTripCubit',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> updateTripStatus(TripStatus nextStatus) async {
    final trip = state.activeTrip;
    if (trip == null) {
      return;
    }
    log(
      'DriverTripCubit: updating tripId=${trip.id} to ${nextStatus.name}.',
      name: 'DriverTripCubit',
    );
    try {
      await _updateTripStatusUseCase.execute(
        UpdateTripStatusRequest(tripId: trip.id, nextStatus: nextStatus),
      );
      emit(state.copyWith(tripUpdateFailed: false));
    } catch (error, stackTrace) {
      log(
        'DriverTripCubit: trip update failed.',
        name: 'DriverTripCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(state.copyWith(tripUpdateFailed: true));
    }
  }

  Future<void> cancelTrip({
    required String tripId,
    required String driverId,
    required DriverCancellationReason reason,
    String? note,
  }) async {
    emit(state.copyWith(isCancelling: true, cancelFailed: false));
    try {
      await _cancelTripByDriverUseCase.execute(
        CancelTripByDriverRequest(
          tripId: tripId,
          driverId: driverId,
          reason: reason,
          note: note,
        ),
      );
      emit(state.copyWith(isCancelling: false, cancelFailed: false));
    } on TripCancellationNotAllowedException {
      emit(state.copyWith(isCancelling: false, cancelFailed: true));
    } catch (error, stackTrace) {
      log(
        'DriverTripCubit: cancellation failed.',
        name: 'DriverTripCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(state.copyWith(isCancelling: false, cancelFailed: true));
    }
  }

  Future<void> markNoShow() async {
    final trip = state.activeTrip;
    final driverId = state.driverId;
    if (trip == null || driverId == null) {
      return;
    }
    emit(state.copyWith(isMarkingNoShow: true, noShowFailed: false));
    try {
      await _markTripNoShowUseCase.execute(
        MarkTripNoShowRequest(tripId: trip.id, driverId: driverId),
      );
      emit(state.copyWith(isMarkingNoShow: false, noShowFailed: false));
    } on TripNoShowNotAllowedException {
      emit(state.copyWith(isMarkingNoShow: false, noShowFailed: true));
    } catch (error, stackTrace) {
      log(
        'DriverTripCubit: no-show failed.',
        name: 'DriverTripCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(state.copyWith(isMarkingNoShow: false, noShowFailed: true));
    }
  }

  Future<void> respondToExtension(String tripId, bool accepted) async {
    log(
      'DriverTripCubit: responding to extension tripId=$tripId accepted=$accepted.',
      name: 'DriverTripCubit',
    );
    try {
      await _respondTripExtensionUseCase.execute(
        RespondTripExtensionRequest(tripId: tripId, accepted: accepted),
      );
    } catch (error, stackTrace) {
      log(
        'DriverTripCubit: extension response failed.',
        name: 'DriverTripCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(state.copyWith(tripUpdateFailed: true));
    }
  }

  @override
  Future<void> close() async {
    await _inboxSubscription?.cancel();
    await _tripSubscription?.cancel();
    return super.close();
  }
}

class _DriverCancelPayload {
  const _DriverCancelPayload({required this.reason, this.note});

  final DriverCancellationReason reason;
  final String? note;
}

class _DriverCancelSheet extends StatefulWidget {
  const _DriverCancelSheet({required this.reasons});

  final List<_DriverCancelReasonOption> reasons;

  @override
  State<_DriverCancelSheet> createState() => _DriverCancelSheetState();
}

class _DriverCancelSheetState extends State<_DriverCancelSheet> {
  DriverCancellationReason? _selectedReason;
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectField<DriverCancellationReason>(
          value: _selectedReason,
          labelText: l10n.driverCancelTripReasonLabel,
          items: widget.reasons
              .map(
                (option) => DropdownMenuItem(
                  value: option.reason,
                  child: Text(option.label),
                ),
              )
              .toList(growable: false),
          onChanged: (value) {
            setState(() {
              _selectedReason = value;
            });
          },
          debugLabel: 'driverCancelTripReason',
        ),
        SizedBox(height: AppSpacingSemantics.gapStack),
        AppTextField(
          controller: _noteController,
          labelText: l10n.driverCancelTripNoteLabel,
          hintText: l10n.driverCancelTripNoteHint,
          maxLines: 3,
        ),
        SizedBox(height: AppSpacingSemantics.gapStack),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: l10n.keepTripCta,
                variant: AppButtonVariant.secondary,
                isFullWidth: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            SizedBox(width: AppSpacingSemantics.gapInline),
            Expanded(
              child: AppButton(
                label: l10n.driverCancelTripConfirmCta,
                variant: AppButtonVariant.danger,
                isFullWidth: true,
                onPressed: _selectedReason == null
                    ? null
                    : () => Navigator.of(context).pop(
                        _DriverCancelPayload(
                          reason: _selectedReason!,
                          note: _noteController.text.trim().isEmpty
                              ? null
                              : _noteController.text.trim(),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DriverCancelReasonOption {
  const _DriverCancelReasonOption({required this.reason, required this.label});

  final DriverCancellationReason reason;
  final String label;
}
