import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/theme/app_sheet_tokens.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/theme/semantic/app_tones.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../../auth/presentation/bloc/session_state.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../../fleet/domain/use_cases/fetch_vehicle.dart';
import '../../domain/entities/map_availability_reason.dart';
import '../../domain/entities/driver_location.dart';
import '../../domain/use_cases/get_map_availability.dart';
import '../../domain/use_cases/load_available_drivers.dart';
import '../../../../app/di/injection.dart';
import '../../../profiles/domain/entities/user_profile.dart';
import '../../../profiles/domain/use_cases/fetch_user_profile.dart';
import '../../../trips/domain/entities/extension_request_status.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_status.dart';
import '../../../trips/domain/use_cases/can_request_extension.dart';
import '../../../trips/domain/use_cases/assign_driver.dart';
import '../../../trips/domain/use_cases/cancel_trip_by_client.dart';
import '../../../trips/domain/use_cases/create_immediate_trip_request.dart';
import '../../../trips/domain/use_cases/request_trip_extension.dart';
import '../../../trips/domain/use_cases/trip_cancellation_exceptions.dart';
import '../../../trips/domain/use_cases/watch_trip.dart';
import '../../../trips/presentation/tokens/trip_status_presentation.dart';
import '../../../trips/presentation/widgets/trip_tracking_card.dart';
import '../../../trips/presentation/widgets/trip_status_timeline.dart';
import '../../../home/presentation/bloc/trip_ui_state.dart';
import '../../../home/presentation/bloc/trip_ui_cubit.dart';
import '../../../home/presentation/mappers/trip_ui_state_mapper.dart';
import '../../../home/presentation/widgets/sheets/destination_selection_sheet.dart';
import '../../../home/presentation/widgets/sheets/pickup_selection_sheet.dart';
import '../../../home/presentation/widgets/sheets/requesting_trip_sheet.dart';
import '../../../home/presentation/widgets/sheets/trip_preview_sheet.dart';
import '../../../home/presentation/widgets/trip_sheet_controller.dart';
import '../widgets/map_surface.dart';

class ClientRequestRideScreen extends StatelessWidget {
  const ClientRequestRideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ClientRequestRideCubit(
        getMapAvailabilityUseCase: serviceLocator<GetMapAvailabilityUseCase>(),
        loadAvailableDriversUseCase:
            serviceLocator<LoadAvailableDriversUseCase>(),
        createImmediateTripRequestUseCase:
            serviceLocator<CreateImmediateTripRequestUseCase>(),
        assignDriverUseCase: serviceLocator<AssignDriverUseCase>(),
        cancelTripByClientUseCase:
            serviceLocator<CancelTripByClientUseCase>(),
        watchTripUseCase: serviceLocator<WatchTripUseCase>(),
        fetchUserProfileUseCase: serviceLocator<FetchUserProfileUseCase>(),
        fetchVehicleUseCase: serviceLocator<FetchVehicleUseCase>(),
        canRequestExtensionUseCase:
            serviceLocator<CanRequestExtensionUseCase>(),
        requestTripExtensionUseCase:
            serviceLocator<RequestTripExtensionUseCase>(),
      ),
      child: const _ClientRequestRideView(),
    );
  }
}

class _ClientRequestRideView extends StatefulWidget {
  const _ClientRequestRideView();

  @override
  State<_ClientRequestRideView> createState() => _ClientRequestRideViewState();
}

class _ClientRequestRideViewState extends State<_ClientRequestRideView> {
  static const CameraPosition _defaultCamera = CameraPosition(
    target: LatLng(38.7223, -9.1393),
    zoom: 12,
  );
  static const TripUiStateMapper _tripUiStateMapper = TripUiStateMapper();

  bool _showCancelConfirmation = false;

  @override
  void initState() {
    super.initState();
    final sessionState = context.read<SessionBloc>().state;
    if (sessionState is SessionAuthenticated) {
      context
          .read<ClientRequestRideCubit>()
          .load(clientId: sessionState.profile.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClientRequestRideCubit, ClientRequestRideState>(
      listener: _syncTripUiState,
      builder: (context, state) {
        final tripUiState = context.watch<TripUiCubit>().state;
        final markers = state.drivers
            .map(
              (driver) => Marker(
                markerId: MarkerId(driver.id),
                position: LatLng(driver.latitude, driver.longitude),
                infoWindow: InfoWindow(title: driver.name),
              ),
            )
            .toSet();
        final polylines = _buildPolylines(context, state.activeTrip);
        final routePreview = _buildRoutePreview(context, state.activeTrip);

        return MapSurface(
          cameraPosition: _defaultCamera,
          markers: markers,
          polylines: polylines,
          mapAvailable: state.mapStatus != ClientRequestMapStatus.error,
          routePreview: routePreview,
          overlayTitle: _overlayTitle(context, state),
          overlayCollapsedMessage: _overlayMessage(context, state),
          overlayExpandedContent: _overlayContent(context, state),
          overlay: TripSheetController(
            tripUiState: tripUiState,
            contentBuilder: (context, uiState, scrollController) {
              return _buildTripSheetContent(context, state, uiState);
            },
          ),
          maxOverlayHeightFactor: AppSheetTokens.full,
        );
      },
    );
  }

  void _syncTripUiState(
    BuildContext context,
    ClientRequestRideState state,
  ) {
    final tripUiCubit = context.read<TripUiCubit>();
    final nextState = _tripUiStateForRequest(state);
    if (nextState != null && tripUiCubit.state != nextState) {
      log(
        'ClientRequestRideView: syncing TripUiState to ${nextState.name}.',
        name: 'ClientRequestRideView',
      );
      tripUiCubit.transitionTo(nextState);
      return;
    }
  }

  TripUiState? _tripUiStateForRequest(ClientRequestRideState state) {
    switch (state.requestStatus) {
      case ClientRequestStatus.requesting:
        return TripUiState.requestSubmitting;
      case ClientRequestStatus.searching:
        return TripUiState.matchingSearching;
      case ClientRequestStatus.assigned:
        return TripUiState.assignedPending;
      case ClientRequestStatus.failed:
        return TripUiState.matchFailed;
      case ClientRequestStatus.cancelledByClient:
        return TripUiState.canceled;
      case ClientRequestStatus.cancelledByDriver:
        return TripUiState.driverCanceled;
      case ClientRequestStatus.notAttended:
      case ClientRequestStatus.noShow:
        return TripUiState.canceled;
      case ClientRequestStatus.accepted:
        return _tripUiStateMapper.fromStatus(state.activeTrip?.status);
      case ClientRequestStatus.idle:
        return null;
    }
  }

  Widget _buildTripSheetContent(
    BuildContext context,
    ClientRequestRideState state,
    TripUiState tripUiState,
  ) {
    switch (tripUiState) {
      case TripUiState.noActiveTrip:
      case TripUiState.pickupSelection:
        return _buildPickupSelectionContent(context, state, tripUiState);
      case TripUiState.destinationSelection:
        return _buildDestinationSelectionContent(context, state, tripUiState);
      case TripUiState.tripPreview:
        return _buildTripPreviewContent(context, state, tripUiState);
      case TripUiState.requestSubmitting:
      case TripUiState.matchingSearching:
      case TripUiState.matchFailed:
      case TripUiState.canceled:
      case TripUiState.driverCanceled:
      case TripUiState.recoveryRequired:
        return RequestingTripSheet(
          tripUiState: tripUiState,
          onCancelRequest: () => _cancelRequest(context, state),
          onReset: () => _resetRequest(context),
          isCancelling: state.isCancelling,
        );
      case TripUiState.assignedPending:
      case TripUiState.driverEnRoute:
      case TripUiState.arrivedAtPickup:
      case TripUiState.inTrip:
      case TripUiState.arrivedDestination:
      case TripUiState.finalizationWindow:
      case TripUiState.completedReceipt:
        return _TripTrackingContent(state: state);
    }
  }

  Widget _buildPickupSelectionContent(
    BuildContext context,
    ClientRequestRideState state,
    TripUiState tripUiState,
  ) {
    final fallback = _buildMapStatusView(context, state);
    if (fallback != null) {
      return fallback;
    }
    return PickupSelectionSheet(
      tripUiState: tripUiState,
      pickupValue: _formatCoordinateLabel(
        context,
        state.activeTrip?.pickup ?? _defaultPickup,
      ),
      onConfirmPickup: () => _confirmPickup(context),
      onCancel: () => _resetSelection(context),
    );
  }

  Widget _buildDestinationSelectionContent(
    BuildContext context,
    ClientRequestRideState state,
    TripUiState tripUiState,
  ) {
    final fallback = _buildMapStatusView(context, state);
    if (fallback != null) {
      return fallback;
    }
    return DestinationSelectionSheet(
      tripUiState: tripUiState,
      destinationValue: _formatCoordinateLabel(
        context,
        state.activeTrip?.dropoff ?? _defaultDestination,
      ),
      onConfirmDestination: () => _confirmDestination(context),
      onBack: () => _backToPickup(context),
    );
  }

  Widget _buildTripPreviewContent(
    BuildContext context,
    ClientRequestRideState state,
    TripUiState tripUiState,
  ) {
    final fallback = _buildMapStatusView(context, state);
    if (fallback != null) {
      return fallback;
    }
    return TripPreviewSheet(
      tripUiState: tripUiState,
      pickupValue: _formatCoordinateLabel(
        context,
        state.activeTrip?.pickup ?? _defaultPickup,
      ),
      destinationValue: _formatCoordinateLabel(
        context,
        state.activeTrip?.dropoff ?? _defaultDestination,
      ),
      onRequestTrip: () => _requestTrip(context, state),
      onBack: () => _backToDestination(context),
      isRequesting: state.isRequesting,
    );
  }

  Widget? _buildMapStatusView(
    BuildContext context,
    ClientRequestRideState state,
  ) {
    final l10n = context.l10n;
    switch (state.mapStatus) {
      case ClientRequestMapStatus.loading:
        return AppStateView(
          variant: AppStateViewVariant.loading,
          title: l10n.loadingMapTitle,
          message: l10n.loadingMapMessage,
        );
      case ClientRequestMapStatus.error:
        return AppStateView(
          variant: AppStateViewVariant.error,
          title: l10n.errorMapTitle,
          message: _mapErrorMessage(context, state.failureReason),
          action: AppButton(
            label: l10n.retryAction,
            onPressed: () =>
                context.read<ClientRequestRideCubit>().reloadDrivers(),
            variant: AppButtonVariant.secondary,
          ),
        );
      case ClientRequestMapStatus.empty:
        return AppStateView(
          variant: AppStateViewVariant.empty,
          title: l10n.emptyDriversTitle,
          message: l10n.emptyDriversMessage,
          action: AppButton(
            label: l10n.retryAction,
            onPressed: () =>
                context.read<ClientRequestRideCubit>().reloadDrivers(),
            variant: AppButtonVariant.secondary,
          ),
        );
      case ClientRequestMapStatus.ready:
        return null;
    }
  }

  void _confirmPickup(BuildContext context) {
    log(
      'ClientRequestRideView: confirm pickup selection.',
      name: 'ClientRequestRideView',
    );
    final tripUiCubit = context.read<TripUiCubit>();
    if (tripUiCubit.state == TripUiState.noActiveTrip) {
      tripUiCubit.transitionTo(TripUiState.pickupSelection);
    }
    tripUiCubit.transitionTo(TripUiState.destinationSelection);
  }

  void _confirmDestination(BuildContext context) {
    log(
      'ClientRequestRideView: confirm destination selection.',
      name: 'ClientRequestRideView',
    );
    context.read<TripUiCubit>().transitionTo(TripUiState.tripPreview);
  }

  void _backToPickup(BuildContext context) {
    log(
      'ClientRequestRideView: back to pickup selection.',
      name: 'ClientRequestRideView',
    );
    context
        .read<TripUiCubit>()
        .transitionTo(TripUiState.pickupSelection);
  }

  void _backToDestination(BuildContext context) {
    log(
      'ClientRequestRideView: back to destination selection.',
      name: 'ClientRequestRideView',
    );
    context
        .read<TripUiCubit>()
        .transitionTo(TripUiState.destinationSelection);
  }

  void _requestTrip(BuildContext context, ClientRequestRideState state) {
    log(
      'ClientRequestRideView: requesting trip from preview.',
      name: 'ClientRequestRideView',
    );
    context.read<TripUiCubit>().transitionTo(TripUiState.requestSubmitting);
    context.read<ClientRequestRideCubit>().requestRide();
  }

  void _resetSelection(BuildContext context) {
    log(
      'ClientRequestRideView: resetting pickup selection.',
      name: 'ClientRequestRideView',
    );
    context.read<TripUiCubit>().transitionTo(TripUiState.noActiveTrip);
  }

  void _cancelRequest(
    BuildContext context,
    ClientRequestRideState state,
  ) {
    log(
      'ClientRequestRideView: cancelling request.',
      name: 'ClientRequestRideView',
    );
    if (state.activeTrip == null) {
      context.read<ClientRequestRideCubit>().resetRequest();
      context.read<TripUiCubit>().transitionTo(TripUiState.noActiveTrip);
      return;
    }
    context.read<ClientRequestRideCubit>().cancelTrip();
    context.read<TripUiCubit>().transitionTo(TripUiState.canceled);
  }

  void _resetRequest(BuildContext context) {
    log(
      'ClientRequestRideView: resetting request flow.',
      name: 'ClientRequestRideView',
    );
    context.read<ClientRequestRideCubit>().resetRequest();
    context.read<TripUiCubit>().transitionTo(TripUiState.noActiveTrip);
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

  String _overlayTitle(
    BuildContext context,
    ClientRequestRideState state,
  ) {
    final l10n = context.l10n;
    switch (state.requestStatus) {
      case ClientRequestStatus.requesting:
      case ClientRequestStatus.searching:
        return l10n.clientRequestingRideTitle;
      case ClientRequestStatus.assigned:
        return _trackingOverlayTitle(context, state);
      case ClientRequestStatus.accepted:
        return _trackingOverlayTitle(context, state);
      case ClientRequestStatus.notAttended:
        return l10n.clientNotAttendedTitle;
      case ClientRequestStatus.noShow:
        return l10n.clientNoShowTitle;
      case ClientRequestStatus.cancelledByClient:
        return l10n.clientTripCancelledTitle;
      case ClientRequestStatus.cancelledByDriver:
        return l10n.clientTripCancelledByDriverTitle;
      case ClientRequestStatus.failed:
        return l10n.clientRequestFailedTitle;
      case ClientRequestStatus.idle:
        break;
    }
    switch (state.mapStatus) {
      case ClientRequestMapStatus.loading:
        return l10n.loadingMapTitle;
      case ClientRequestMapStatus.error:
        return l10n.errorMapTitle;
      case ClientRequestMapStatus.empty:
        return l10n.emptyDriversTitle;
      case ClientRequestMapStatus.ready:
        return l10n.clientRideReadyTitle;
    }
  }

  String _overlayMessage(
    BuildContext context,
    ClientRequestRideState state,
  ) {
    final l10n = context.l10n;
    switch (state.requestStatus) {
      case ClientRequestStatus.requesting:
      case ClientRequestStatus.searching:
        return l10n.clientRequestingRideMessage;
      case ClientRequestStatus.assigned:
        return _trackingOverlayMessage(context, state);
      case ClientRequestStatus.accepted:
        return _trackingOverlayMessage(context, state);
      case ClientRequestStatus.notAttended:
        return l10n.clientNotAttendedMessage;
      case ClientRequestStatus.noShow:
        return _noShowMessage(context, state);
      case ClientRequestStatus.cancelledByClient:
        return l10n.clientTripCancelledMessage;
      case ClientRequestStatus.cancelledByDriver:
        return l10n.clientTripCancelledByDriverMessage;
      case ClientRequestStatus.failed:
        return l10n.clientRequestFailedMessage;
      case ClientRequestStatus.idle:
        break;
    }
    switch (state.mapStatus) {
      case ClientRequestMapStatus.loading:
        return l10n.loadingMapMessage;
      case ClientRequestMapStatus.error:
        return _mapErrorMessage(context, state.failureReason);
      case ClientRequestMapStatus.empty:
        return l10n.emptyDriversMessage;
      case ClientRequestMapStatus.ready:
        return l10n.clientDriversAvailableCount(state.drivers.length);
    }
  }

  String _trackingOverlayTitle(
    BuildContext context,
    ClientRequestRideState state,
  ) {
    final trip = state.activeTrip;
    if (trip == null) {
      return context.l10n.tripTrackingTitle;
    }
    return context.l10n.tripTrackingTitle;
  }

  String _trackingOverlayMessage(
    BuildContext context,
    ClientRequestRideState state,
  ) {
    final trip = state.activeTrip;
    if (trip == null) {
      return context.l10n.tripDataUnavailableMessage;
    }
    return _statusLabel(context, trip.status);
  }

  Widget _overlayContent(
    BuildContext context,
    ClientRequestRideState state,
  ) {
    final l10n = context.l10n;
    switch (state.requestStatus) {
      case ClientRequestStatus.requesting:
      case ClientRequestStatus.searching:
        return AppStateView(
          variant: AppStateViewVariant.loading,
          title: l10n.clientRequestingRideTitle,
          message: l10n.clientRequestingRideMessage,
        );
      case ClientRequestStatus.assigned:
        return _TripTrackingContent(state: state);
      case ClientRequestStatus.accepted:
        return _TripTrackingContent(state: state);
      case ClientRequestStatus.notAttended:
        return AppStateView(
          variant: AppStateViewVariant.empty,
          title: l10n.clientNotAttendedTitle,
          message: l10n.clientNotAttendedMessage,
          action: AppButton(
            label: l10n.retryAction,
            onPressed: () =>
                context.read<ClientRequestRideCubit>().resetRequest(),
            variant: AppButtonVariant.secondary,
          ),
        );
      case ClientRequestStatus.noShow:
        return AppStateView(
          variant: AppStateViewVariant.empty,
          title: l10n.clientNoShowTitle,
          message: _noShowMessage(context, state),
          action: AppButton(
            label: l10n.clientCancelTripResetCta,
            onPressed: () =>
                context.read<ClientRequestRideCubit>().resetRequest(),
            variant: AppButtonVariant.secondary,
          ),
        );
      case ClientRequestStatus.cancelledByClient:
        return AppStateView(
          variant: AppStateViewVariant.empty,
          title: l10n.clientTripCancelledTitle,
          message: _cancelledMessage(context, state),
          action: AppButton(
            label: l10n.clientCancelTripResetCta,
            onPressed: () =>
                context.read<ClientRequestRideCubit>().resetRequest(),
            variant: AppButtonVariant.secondary,
          ),
        );
      case ClientRequestStatus.cancelledByDriver:
        return AppStateView(
          variant: AppStateViewVariant.empty,
          title: l10n.clientTripCancelledByDriverTitle,
          message: _cancelledMessage(context, state),
          action: AppButton(
            label: l10n.clientCancelTripResetCta,
            onPressed: () =>
                context.read<ClientRequestRideCubit>().resetRequest(),
            variant: AppButtonVariant.secondary,
          ),
        );
      case ClientRequestStatus.failed:
        return AppStateView(
          variant: AppStateViewVariant.error,
          title: _requestFailureTitle(context, state.requestFailureReason),
          message: _requestFailureMessage(context, state.requestFailureReason),
          action: AppButton(
            label: l10n.retryAction,
            onPressed: () =>
                context.read<ClientRequestRideCubit>().resetRequest(),
            variant: AppButtonVariant.secondary,
          ),
        );
      case ClientRequestStatus.idle:
        break;
    }
    switch (state.mapStatus) {
      case ClientRequestMapStatus.loading:
        return AppStateView(
          variant: AppStateViewVariant.loading,
          title: l10n.loadingMapTitle,
          message: l10n.loadingMapMessage,
        );
      case ClientRequestMapStatus.error:
        return AppStateView(
          variant: AppStateViewVariant.error,
          title: l10n.errorMapTitle,
          message: _mapErrorMessage(context, state.failureReason),
          action: AppButton(
            label: l10n.retryAction,
            onPressed: () =>
                context.read<ClientRequestRideCubit>().reloadDrivers(),
            variant: AppButtonVariant.secondary,
          ),
        );
      case ClientRequestMapStatus.empty:
        return AppStateView(
          variant: AppStateViewVariant.empty,
          title: l10n.emptyDriversTitle,
          message: l10n.emptyDriversMessage,
          action: AppButton(
            label: l10n.retryAction,
            onPressed: () =>
                context.read<ClientRequestRideCubit>().reloadDrivers(),
            variant: AppButtonVariant.secondary,
          ),
        );
      case ClientRequestMapStatus.ready:
        return Padding(
          padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.clientRideReadyTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: AppSpacingSemantics.gapInline),
              Text(
                l10n.clientRideReadyMessage,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              SizedBox(height: AppSpacingSemantics.gapStack),
              AppButton(
                label: l10n.ctaRequestRide,
                onPressed: state.isRequesting
                    ? null
                    : () =>
                        context.read<ClientRequestRideCubit>().requestRide(),
                isFullWidth: true,
                isLoading: state.isRequesting,
              ),
            ],
          ),
        );
    }
  }

  String _requestFailureTitle(
    BuildContext context,
    ClientRequestFailureReason reason,
  ) {
    final l10n = context.l10n;
    switch (reason) {
      case ClientRequestFailureReason.debtLimit:
        return l10n.clientDebtLimitTitle;
      case ClientRequestFailureReason.none:
      case ClientRequestFailureReason.unknown:
        return l10n.clientRequestFailedTitle;
    }
  }

  String _requestFailureMessage(
    BuildContext context,
    ClientRequestFailureReason reason,
  ) {
    final l10n = context.l10n;
    switch (reason) {
      case ClientRequestFailureReason.debtLimit:
        return l10n.clientDebtLimitMessage;
      case ClientRequestFailureReason.none:
      case ClientRequestFailureReason.unknown:
        return l10n.clientRequestFailedMessage;
    }
  }

  MapSurfaceRoutePreview _buildRoutePreview(
    BuildContext context,
    Trip? activeTrip,
  ) {
    final l10n = context.l10n;
    final pickup = activeTrip?.pickup ?? _defaultPickup;
    final destination = activeTrip?.dropoff ?? _defaultDestination;
    return MapSurfaceRoutePreview(
      pickupTitle: l10n.pickupLabel,
      pickupValue: _formatCoordinateLabel(context, pickup),
      destinationTitle: l10n.destinationLabel,
      destinationValue: _formatCoordinateLabel(context, destination),
      etaTitle: l10n.tripEtaLabel,
      etaValue: l10n.durationMinutesValue(12),
      pathPoints: const [
        Offset(0.1, 0.2),
        Offset(0.35, 0.35),
        Offset(0.6, 0.5),
        Offset(0.85, 0.75),
      ],
    );
  }

  String _mapErrorMessage(
    BuildContext context,
    MapAvailabilityReason? reason,
  ) {
    final l10n = context.l10n;
    switch (reason) {
      case MapAvailabilityReason.mapsDisabled:
        return l10n.mapDisabledMessage;
      case MapAvailabilityReason.mapsUnavailableWeb:
        return l10n.mapUnavailableWebMessage;
      case MapAvailabilityReason.missingApiKey:
        return l10n.mapMissingApiKeyMessage;
      case MapAvailabilityReason.platformUnavailable:
        return l10n.mapPlatformUnavailableMessage;
      case MapAvailabilityReason.platformError:
        return l10n.mapPlatformErrorMessage;
      case MapAvailabilityReason.unknown:
      case null:
        return l10n.mapUnavailableMessage;
    }
  }
}

class ClientRequestRideState {
  const ClientRequestRideState({
    required this.mapStatus,
    required this.requestStatus,
    this.failureReason,
    this.drivers = const [],
    this.activeTrip,
    this.clientId,
    this.isRequesting = false,
    this.driverProfile,
    this.vehicle,
    this.driverDetailsStatus = DriverDetailsStatus.idle,
    this.requestFailureReason = ClientRequestFailureReason.none,
    this.canRequestExtension = false,
    this.isCancelling = false,
    this.cancelFailed = false,
  });

  final ClientRequestMapStatus mapStatus;
  final ClientRequestStatus requestStatus;
  final MapAvailabilityReason? failureReason;
  final List<DriverLocation> drivers;
  final Trip? activeTrip;
  final String? clientId;
  final bool isRequesting;
  final UserProfile? driverProfile;
  final Vehicle? vehicle;
  final DriverDetailsStatus driverDetailsStatus;
  final ClientRequestFailureReason requestFailureReason;
  final bool canRequestExtension;
  final bool isCancelling;
  final bool cancelFailed;

  ClientRequestRideState copyWith({
    ClientRequestMapStatus? mapStatus,
    ClientRequestStatus? requestStatus,
    MapAvailabilityReason? failureReason,
    List<DriverLocation>? drivers,
    Trip? activeTrip,
    String? clientId,
    bool? isRequesting,
    UserProfile? driverProfile,
    Vehicle? vehicle,
    DriverDetailsStatus? driverDetailsStatus,
    ClientRequestFailureReason? requestFailureReason,
    bool? canRequestExtension,
    bool? isCancelling,
    bool? cancelFailed,
  }) {
    return ClientRequestRideState(
      mapStatus: mapStatus ?? this.mapStatus,
      requestStatus: requestStatus ?? this.requestStatus,
      failureReason: failureReason ?? this.failureReason,
      drivers: drivers ?? this.drivers,
      activeTrip: activeTrip ?? this.activeTrip,
      clientId: clientId ?? this.clientId,
      isRequesting: isRequesting ?? this.isRequesting,
      driverProfile: driverProfile ?? this.driverProfile,
      vehicle: vehicle ?? this.vehicle,
      driverDetailsStatus: driverDetailsStatus ?? this.driverDetailsStatus,
      requestFailureReason:
          requestFailureReason ?? this.requestFailureReason,
      canRequestExtension: canRequestExtension ?? this.canRequestExtension,
      isCancelling: isCancelling ?? this.isCancelling,
      cancelFailed: cancelFailed ?? this.cancelFailed,
    );
  }
}

class ClientRequestRideCubit extends Cubit<ClientRequestRideState> {
  ClientRequestRideCubit({
    required GetMapAvailabilityUseCase getMapAvailabilityUseCase,
    required LoadAvailableDriversUseCase loadAvailableDriversUseCase,
    required CreateImmediateTripRequestUseCase createImmediateTripRequestUseCase,
    required AssignDriverUseCase assignDriverUseCase,
    required CancelTripByClientUseCase cancelTripByClientUseCase,
    required WatchTripUseCase watchTripUseCase,
    required FetchUserProfileUseCase fetchUserProfileUseCase,
    required FetchVehicleUseCase fetchVehicleUseCase,
    required CanRequestExtensionUseCase canRequestExtensionUseCase,
    required RequestTripExtensionUseCase requestTripExtensionUseCase,
  })  : _getMapAvailabilityUseCase = getMapAvailabilityUseCase,
        _loadAvailableDriversUseCase = loadAvailableDriversUseCase,
        _createImmediateTripRequestUseCase = createImmediateTripRequestUseCase,
        _assignDriverUseCase = assignDriverUseCase,
        _cancelTripByClientUseCase = cancelTripByClientUseCase,
        _watchTripUseCase = watchTripUseCase,
        _fetchUserProfileUseCase = fetchUserProfileUseCase,
        _fetchVehicleUseCase = fetchVehicleUseCase,
        _canRequestExtensionUseCase = canRequestExtensionUseCase,
        _requestTripExtensionUseCase = requestTripExtensionUseCase,
        super(
          const ClientRequestRideState(
            mapStatus: ClientRequestMapStatus.loading,
            requestStatus: ClientRequestStatus.idle,
          ),
        );

  final GetMapAvailabilityUseCase _getMapAvailabilityUseCase;
  final LoadAvailableDriversUseCase _loadAvailableDriversUseCase;
  final CreateImmediateTripRequestUseCase _createImmediateTripRequestUseCase;
  final AssignDriverUseCase _assignDriverUseCase;
  final CancelTripByClientUseCase _cancelTripByClientUseCase;
  final WatchTripUseCase _watchTripUseCase;
  final FetchUserProfileUseCase _fetchUserProfileUseCase;
  final FetchVehicleUseCase _fetchVehicleUseCase;
  final CanRequestExtensionUseCase _canRequestExtensionUseCase;
  final RequestTripExtensionUseCase _requestTripExtensionUseCase;
  StreamSubscription<Trip>? _tripSubscription;

  Future<void> load({required String clientId}) async {
    log('ClientRequestRideCubit: loading map state.',
        name: 'ClientRequestRideCubit');
    emit(
      state.copyWith(
        mapStatus: ClientRequestMapStatus.loading,
        requestStatus: ClientRequestStatus.idle,
        clientId: clientId,
        failureReason: null,
        activeTrip: null,
        isRequesting: false,
        driverProfile: null,
        vehicle: null,
        driverDetailsStatus: DriverDetailsStatus.idle,
        requestFailureReason: ClientRequestFailureReason.none,
        isCancelling: false,
        cancelFailed: false,
      ),
    );
    await _loadMapAndDrivers();
  }

  Future<void> reloadDrivers() async {
    log('ClientRequestRideCubit: reloading drivers.',
        name: 'ClientRequestRideCubit');
    emit(state.copyWith(mapStatus: ClientRequestMapStatus.loading));
    await _loadMapAndDrivers();
  }

  Future<void> _loadMapAndDrivers() async {
    try {
      final availability = await _getMapAvailabilityUseCase.call();
      if (!availability.isAvailable) {
        log('ClientRequestRideCubit: map unavailable.',
            name: 'ClientRequestRideCubit');
        emit(
          state.copyWith(
            mapStatus: ClientRequestMapStatus.error,
            failureReason: availability.reason,
          ),
        );
        return;
      }
      final drivers = await _loadAvailableDriversUseCase.call();
      if (drivers.isEmpty) {
        log('ClientRequestRideCubit: no drivers available.',
            name: 'ClientRequestRideCubit');
        emit(
          state.copyWith(
            mapStatus: ClientRequestMapStatus.empty,
            drivers: const [],
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          mapStatus: ClientRequestMapStatus.ready,
          drivers: drivers,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'ClientRequestRideCubit: failed to load.',
        name: 'ClientRequestRideCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(mapStatus: ClientRequestMapStatus.error),
      );
    }
  }

  Future<void> requestRide() async {
    final clientId = state.clientId;
    if (clientId == null || state.isRequesting) {
      return;
    }
    log('ClientRequestRideCubit: requesting ride for clientId=$clientId.',
        name: 'ClientRequestRideCubit');
    emit(
      state.copyWith(
        isRequesting: true,
        requestStatus: ClientRequestStatus.requesting,
      ),
    );
    try {
      final trip = await _createImmediateTripRequestUseCase.execute(
        CreateImmediateTripRequest(
          clientId: clientId,
          pickup: _defaultPickup,
          destination: _defaultDestination,
        ),
      );
      log('ClientRequestRideCubit: trip created tripId=${trip.id}.',
          name: 'ClientRequestRideCubit');
      emit(
        state.copyWith(
          activeTrip: trip,
          requestStatus: ClientRequestStatus.searching,
          requestFailureReason: ClientRequestFailureReason.none,
        ),
      );
      final assigned = await _assignDriverUseCase.execute(trip.id);
      log('ClientRequestRideCubit: driver assigned tripId=${assigned.id}.',
          name: 'ClientRequestRideCubit');
      emit(
        state.copyWith(
          activeTrip: assigned,
          requestStatus: ClientRequestStatus.assigned,
          isRequesting: false,
          requestFailureReason: ClientRequestFailureReason.none,
        ),
      );
      await _loadDriverDetails(assigned);
      await _watchTrip(assigned.id);
    } on TripRequestBlockedException {
      emit(
        state.copyWith(
          requestStatus: ClientRequestStatus.failed,
          isRequesting: false,
          requestFailureReason: ClientRequestFailureReason.debtLimit,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'ClientRequestRideCubit: failed to request ride.',
        name: 'ClientRequestRideCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          requestStatus: ClientRequestStatus.failed,
          isRequesting: false,
          requestFailureReason: ClientRequestFailureReason.unknown,
        ),
      );
    }
  }

  Future<void> resetRequest() async {
    log('ClientRequestRideCubit: resetting request state.',
        name: 'ClientRequestRideCubit');
    await _tripSubscription?.cancel();
    emit(
      state.copyWith(
        requestStatus: ClientRequestStatus.idle,
        activeTrip: null,
        isRequesting: false,
        driverProfile: null,
        vehicle: null,
        driverDetailsStatus: DriverDetailsStatus.idle,
        requestFailureReason: ClientRequestFailureReason.none,
        canRequestExtension: false,
        isCancelling: false,
        cancelFailed: false,
      ),
    );
  }

  Future<void> requestExtension() async {
    final trip = state.activeTrip;
    if (trip == null || !state.canRequestExtension) {
      return;
    }
    log('ClientRequestRideCubit: requesting extension tripId=${trip.id}.',
        name: 'ClientRequestRideCubit');
    try {
      await _requestTripExtensionUseCase.execute(trip.id);
    } catch (error, stackTrace) {
      log(
        'ClientRequestRideCubit: extension request failed.',
        name: 'ClientRequestRideCubit',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> cancelTrip() async {
    final trip = state.activeTrip;
    if (trip == null || state.isCancelling) {
      return;
    }
    emit(state.copyWith(isCancelling: true, cancelFailed: false));
    try {
      await _cancelTripByClientUseCase.execute(trip.id);
      emit(state.copyWith(isCancelling: false, cancelFailed: false));
    } on TripCancellationNotAllowedException {
      emit(state.copyWith(isCancelling: false, cancelFailed: true));
    } catch (error, stackTrace) {
      log(
        'ClientRequestRideCubit: cancellation failed.',
        name: 'ClientRequestRideCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(state.copyWith(isCancelling: false, cancelFailed: true));
    }
  }

  Future<void> reloadDriverDetails() async {
    final trip = state.activeTrip;
    if (trip == null) {
      return;
    }
    await _loadDriverDetails(trip, forceRefresh: true);
  }

  Future<void> _loadDriverDetails(
    Trip trip, {
    bool forceRefresh = false,
  }) async {
    final driverId = trip.driverId;
    if (driverId == null) {
      emit(
        state.copyWith(
          driverProfile: null,
          vehicle: null,
          driverDetailsStatus: DriverDetailsStatus.idle,
        ),
      );
      return;
    }
    if (!forceRefresh &&
        state.driverDetailsStatus == DriverDetailsStatus.ready &&
        state.driverProfile?.id == driverId &&
        state.vehicle?.id == trip.vehicleId) {
      return;
    }
    log(
      'ClientRequestRideCubit: loading driver details for tripId=${trip.id}.',
      name: 'ClientRequestRideCubit',
    );
    emit(
      state.copyWith(
        driverDetailsStatus: DriverDetailsStatus.loading,
        driverProfile: null,
        vehicle: null,
      ),
    );
    try {
      final driverProfile = await _fetchUserProfileUseCase.execute(driverId);
      Vehicle? vehicle;
      if (trip.vehicleId != null) {
        vehicle = await _fetchVehicleUseCase.execute(trip.vehicleId!);
      }
      emit(
        state.copyWith(
          driverProfile: driverProfile,
          vehicle: vehicle,
          driverDetailsStatus: DriverDetailsStatus.ready,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'ClientRequestRideCubit: driver details load failed.',
        name: 'ClientRequestRideCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(state.copyWith(driverDetailsStatus: DriverDetailsStatus.error));
    }
  }

  Future<void> _watchTrip(String tripId) async {
    await _tripSubscription?.cancel();
    _tripSubscription = _watchTripUseCase.execute(tripId).listen(
      (trip) {
        final nextStatus = _statusForTrip(trip.status);
        emit(
          state.copyWith(
            activeTrip: trip,
            requestStatus: nextStatus,
            canRequestExtension: _canRequestExtensionUseCase.execute(trip),
            cancelFailed: false,
            isCancelling: false,
          ),
        );
        _loadDriverDetails(trip);
      },
      onError: (error, stackTrace) {
        log(
          'ClientRequestRideCubit: trip watch failed.',
          name: 'ClientRequestRideCubit',
          error: error,
          stackTrace: stackTrace,
        );
        emit(state.copyWith(requestStatus: ClientRequestStatus.failed));
      },
    );
  }

  ClientRequestStatus _statusForTrip(TripStatus status) {
    switch (status) {
      case TripStatus.requested:
        return ClientRequestStatus.searching;
      case TripStatus.assigned:
        return ClientRequestStatus.assigned;
      case TripStatus.accepted:
      case TripStatus.enRoute:
      case TripStatus.arrived:
      case TripStatus.inTrip:
      case TripStatus.atDestination:
      case TripStatus.extensionWindow:
      case TripStatus.finalized:
      case TripStatus.charged:
        return ClientRequestStatus.accepted;
      case TripStatus.declined:
        return ClientRequestStatus.notAttended;
      case TripStatus.cancelledByClient:
        return ClientRequestStatus.cancelledByClient;
      case TripStatus.cancelledByDriver:
        return ClientRequestStatus.cancelledByDriver;
      case TripStatus.noShow:
        return ClientRequestStatus.noShow;
    }
  }

  @override
  Future<void> close() async {
    await _tripSubscription?.cancel();
    return super.close();
  }
}

enum ClientRequestMapStatus { loading, error, empty, ready }

enum ClientRequestStatus {
  idle,
  requesting,
  searching,
  assigned,
  accepted,
  notAttended,
  noShow,
  cancelledByClient,
  cancelledByDriver,
  failed,
}

enum DriverDetailsStatus { idle, loading, ready, error }

enum ClientRequestFailureReason { none, debtLimit, unknown }

const GeoPoint _defaultPickup =
    GeoPoint(latitude: 38.7223, longitude: -9.1393);
const GeoPoint _defaultDestination =
    GeoPoint(latitude: 38.7369, longitude: -9.1427);
const TripStatusPresentationTokens _tripStatusPresentationTokens =
    TripStatusPresentationTokens();

String _formatCoordinateLabel(BuildContext context, GeoPoint point) {
  final latitude = formatDecimal(context, point.latitude, 4);
  final longitude = formatDecimal(context, point.longitude, 4);
  return '$latitude, $longitude';
}

class _TripTrackingContent extends StatelessWidget {
  const _TripTrackingContent({required this.state});

  final ClientRequestRideState state;

  @override
  Widget build(BuildContext context) {
    final trip = state.activeTrip;
    final l10n = context.l10n;
    if (trip == null) {
      return AppStateView(
        variant: AppStateViewVariant.empty,
        title: l10n.tripTrackingTitle,
        message: l10n.tripDataUnavailableMessage,
      );
    }
    final statusPresentation =
        _tripStatusPresentationTokens.resolve(trip.status);
    final statusLabel = statusPresentation.localizedLabel(l10n);
    final details = <TripTrackingDetail>[];
    final driverProfile = state.driverProfile;
    if (driverProfile != null) {
      details.add(
        TripTrackingDetail(
          label: l10n.driverNameLabel,
          value: driverProfile.displayName,
        ),
      );
    }
    final vehicle = state.vehicle;
    if (vehicle != null) {
      details.add(
        TripTrackingDetail(
          label: l10n.vehicleInfoLabel,
          value: l10n.vehicleLabel(
            '${vehicle.make} ${vehicle.model}',
            vehicle.licensePlate,
          ),
        ),
      );
    }
    details.addAll(
      _buildMetricDetails(context, trip),
    );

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
          title: l10n.tripTrackingTitle,
          statusLabel: l10n.tripStatusLabel,
          statusValue: statusLabel,
          timeline: TripStatusTimeline(
            items: _tripStatusPresentationTokens.timeline(trip.status),
          ),
          details: details,
          footer: _buildTrackingFooter(context, state),
        ),
      ],
    );
  }

  Widget? _buildTrackingFooter(
    BuildContext context,
    ClientRequestRideState state,
  ) {
    final extensionContent = _buildExtensionFooter(context, state);
    final cancelContent = _buildCancelFooter(context, state);
    if (extensionContent == null && cancelContent == null) {
      return null;
    }
    switch (state.driverDetailsStatus) {
      case DriverDetailsStatus.loading:
        return _buildFooterSection(
          context,
          [
            Text(
              context.l10n.driverDetailsLoadingMessage,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            ..._buildFooterContent(extensionContent, cancelContent),
          ],
        );
      case DriverDetailsStatus.error:
        return _buildFooterSection(
          context,
          [
            Text(
              context.l10n.driverDetailsFailedMessage,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            AppButton(
              label: context.l10n.retryAction,
              onPressed: () =>
                  context.read<ClientRequestRideCubit>().reloadDriverDetails(),
              variant: AppButtonVariant.secondary,
              isFullWidth: true,
            ),
            ..._buildFooterContent(extensionContent, cancelContent),
          ],
        );
      case DriverDetailsStatus.idle:
        return _buildFooterSection(
          context,
          [
            Text(
              context.l10n.tripDataUnavailableMessage,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            ..._buildFooterContent(extensionContent, cancelContent),
          ],
        );
      case DriverDetailsStatus.ready:
        return _buildFooterSection(
          context,
          _buildFooterContent(extensionContent, cancelContent),
        );
    }
  }

  List<Widget> _buildFooterContent(
    Widget? extensionContent,
    Widget? cancelContent,
  ) {
    final items = <Widget>[];
    if (extensionContent != null) {
      items.add(SizedBox(height: AppSpacingSemantics.gapInline));
      items.add(extensionContent);
    }
    if (cancelContent != null) {
      items.add(SizedBox(height: AppSpacingSemantics.gapInline));
      items.add(cancelContent);
    }
    return items;
  }

  Widget? _buildCancelFooter(
    BuildContext context,
    ClientRequestRideState state,
  ) {
    final trip = state.activeTrip;
    if (trip == null || !_canCancelTrip(trip.status)) {
      return null;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_showCancelConfirmation)
          AppBanner(
            title: context.l10n.clientCancelTripConfirmTitle,
            message: context.l10n.clientCancelTripConfirmMessage,
            tone: Tone.warning,
          ),
        if (_showCancelConfirmation)
          SizedBox(height: AppSpacingSemantics.gapInline),
        if (state.cancelFailed)
          Text(
            context.l10n.clientCancelTripFailedMessage,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.error),
          ),
        if (state.cancelFailed) SizedBox(height: AppSpacingSemantics.gapInline),
        if (_showCancelConfirmation)
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: context.l10n.keepTripCta,
                  variant: AppButtonVariant.secondary,
                  isFullWidth: true,
                  onPressed: state.isCancelling
                      ? null
                      : () => _dismissCancelConfirmation(),
                ),
              ),
              SizedBox(width: AppSpacingSemantics.gapInline),
              Expanded(
                child: AppButton(
                  label: context.l10n.clientCancelTripConfirmCta,
                  variant: AppButtonVariant.danger,
                  isFullWidth: true,
                  isLoading: state.isCancelling,
                  onPressed: state.isCancelling
                      ? null
                      : () => _confirmClientCancellation(),
                ),
              ),
            ],
          )
        else
          AppButton(
            label: context.l10n.clientCancelTripCta,
            isFullWidth: true,
            isLoading: state.isCancelling,
            variant: AppButtonVariant.danger,
            onPressed: state.isCancelling
                ? null
                : () => _showCancelPrompt(),
          ),
      ],
    );
  }

  void _showCancelPrompt() {
    if (_showCancelConfirmation) {
      return;
    }
    setState(() {
      _showCancelConfirmation = true;
    });
  }

  void _dismissCancelConfirmation() {
    if (!_showCancelConfirmation) {
      return;
    }
    setState(() {
      _showCancelConfirmation = false;
    });
  }

  void _confirmClientCancellation() {
    if (_showCancelConfirmation) {
      setState(() {
        _showCancelConfirmation = false;
      });
    }
    context.read<ClientRequestRideCubit>().cancelTrip();
  }

  bool _canCancelTrip(TripStatus status) {
    return status == TripStatus.requested ||
        status == TripStatus.assigned ||
        status == TripStatus.accepted ||
        status == TripStatus.enRoute ||
        status == TripStatus.arrived;
  }

  Widget? _buildExtensionFooter(
    BuildContext context,
    ClientRequestRideState state,
  ) {
    final trip = state.activeTrip;
    if (trip == null) {
      return null;
    }
    final l10n = context.l10n;
    switch (trip.extensionStatus) {
      case ExtensionRequestStatus.requested:
        return Text(
          l10n.extensionRequestPendingMessage,
          style: Theme.of(context).textTheme.bodySmall,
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
        break;
    }
    if (!state.canRequestExtension) {
      return null;
    }
    return AppButton(
      label: l10n.requestExtraTimeCta,
      onPressed: () =>
          context.read<ClientRequestRideCubit>().requestExtension(),
      isFullWidth: true,
      variant: AppButtonVariant.secondary,
    );
  }

  Widget _buildFooterSection(
    BuildContext context,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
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

String _statusLabel(BuildContext context, TripStatus status) {
  final presentation = _tripStatusPresentationTokens.resolve(status);
  return presentation.localizedLabel(context.l10n);
}

String _cancelledMessage(
  BuildContext context,
  ClientRequestRideState state,
) {
  final l10n = context.l10n;
  final baseMessage =
      state.requestStatus == ClientRequestStatus.cancelledByDriver
          ? l10n.clientTripCancelledByDriverMessage
          : l10n.clientTripCancelledMessage;
  final trip = state.activeTrip;
  if (trip == null) {
    return baseMessage;
  }
  final feeCents = trip.actualFareCents;
  if (feeCents == null) {
    return baseMessage;
  }
  if (feeCents == 0) {
    return state.requestStatus == ClientRequestStatus.cancelledByDriver
        ? baseMessage
        : l10n.clientCancelTripNoFeeMessage;
  }
  final formatted = (feeCents / 100).toStringAsFixed(2);
  return l10n.clientCancelTripFeeMessage(formatted);
}

String _noShowMessage(
  BuildContext context,
  ClientRequestRideState state,
) {
  final l10n = context.l10n;
  final trip = state.activeTrip;
  if (trip == null || trip.actualFareCents == null) {
    return l10n.clientNoShowMessage;
  }
  final feeCents = trip.actualFareCents!;
  if (feeCents == 0) {
    return l10n.clientNoShowMessage;
  }
  final formatted = (feeCents / 100).toStringAsFixed(2);
  return l10n.clientNoShowFeeMessage(formatted);
}
