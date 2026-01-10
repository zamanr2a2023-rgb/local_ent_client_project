import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/home/controller/home_trip_controller.dart';
import '../../../../app/home/home_model_mapper.dart';
import '../../../../app/home/models/map_state.dart';
import '../../../../app/home/models/ui_event.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_sheet_scaffold.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../../auth/presentation/bloc/session_state.dart';
import '../../../fleet/domain/use_cases/fetch_vehicle.dart';
import '../../../map/domain/entities/map_availability_reason.dart';
import '../../../map/domain/use_cases/get_map_availability.dart';
import '../../../map/domain/use_cases/load_available_drivers.dart';
import '../../../profiles/domain/use_cases/fetch_user_profile.dart';
import '../../../trips/domain/use_cases/assign_driver.dart';
import '../../../trips/domain/use_cases/can_request_extension.dart';
import '../../../trips/domain/use_cases/cancel_trip_by_client.dart';
import '../../../trips/domain/use_cases/create_immediate_trip_request.dart';
import '../../../trips/domain/use_cases/request_trip_extension.dart';
import '../../../trips/domain/use_cases/watch_trip.dart';
import '../../../../app/home/controller/trip_ui_state.dart';
import '../bloc/client_request_ride_cubit.dart';
import '../bloc/trip_ui_cubit.dart';
import '../controllers/home_ui_event_controller.dart';
import '../mappers/trip_map_state_mapper.dart';
import '../mappers/trip_ui_state_mapper.dart';
import '../models/home_trip_defaults.dart';
import '../models/sheet_body_kind.dart';
import '../widgets/map_layer.dart';
import '../widgets/sheet_body_builder.dart';
import '../widgets/sheets/trip_tracking_sheet.dart';

class HomeMapScreen extends StatelessWidget {
  const HomeMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => TripUiCubit()),
        BlocProvider(
          create: (_) => ClientRequestRideCubit(
            getMapAvailabilityUseCase:
                serviceLocator<GetMapAvailabilityUseCase>(),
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
        ),
      ],
      child: RepositoryProvider(
        create: (context) => HomeUiEventController(
          tripUiCubit: context.read<TripUiCubit>(),
          requestRideCubit: context.read<ClientRequestRideCubit>(),
          cancellationPolicyService:
              serviceLocator<CancellationPolicyService>(),
        ),
        child: const _HomeMapView(),
      ),
    );
  }
}

class _HomeMapView extends StatefulWidget {
  const _HomeMapView();

  @override
  State<_HomeMapView> createState() => _HomeMapViewState();
}

class _HomeMapViewState extends State<_HomeMapView> {
  static const CameraPosition _defaultCamera = CameraPosition(
    target: LatLng(38.7223, -9.1393),
    zoom: 12,
  );
  static const TripUiStateMapper _tripUiStateMapper = TripUiStateMapper();
  static const TripMapStateMapper _tripMapStateMapper = TripMapStateMapper();
  static const SheetBodyBuilder _sheetBodyBuilder = SheetBodyBuilder();

  MapState? _lastMapState;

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
        final pickupPoint = state.activeTrip?.pickup ?? state.pickupPoint;
        final destinationPoint =
            state.activeTrip?.dropoff ?? state.destinationPoint;
        final pickupLabel = formatCoordinateLabel(context, pickupPoint);
        final destinationLabel = formatCoordinateLabel(
          context,
          destinationPoint,
        );
        final mapOverlay = deriveMapOverlayModel(
          state: tripUiState,
          l10n: context.l10n,
          pickupLabel: pickupLabel,
          destinationLabel: destinationLabel,
          isRequesting: state.isRequesting,
          isCancelling: state.isCancelling,
        );
        final mapState = _tripMapStateMapper.fromOverlay(
          overlay: mapOverlay,
          drivers: state.drivers,
          activeTrip: state.activeTrip,
          defaultCamera: _defaultCamera,
          fallbackPickup: pickupPoint,
          fallbackDestination: destinationPoint,
          routeColor: Theme.of(context).colorScheme.primary,
          pickupLabel: context.l10n.pickupLabel,
          destinationLabel: context.l10n.destinationLabel,
        );
        _logMapState(mapState);
        final homeModel = deriveHomeModel(
          state: tripUiState,
          l10n: context.l10n,
          pickupLabel: pickupLabel,
          destinationLabel: destinationLabel,
          mapState: mapState,
          isMapAvailable: state.mapStatus != ClientRequestMapStatus.error,
          mapOverlay: mapOverlay,
          isRequesting: state.isRequesting,
          isCancelling: state.isCancelling,
        );
        final controller = context.read<HomeUiEventController>();
        final onEvent =
            (UiEvent event) => unawaited(controller.handle(context, event));
        return Stack(
          children: [
            MapLayer(
              model: homeModel.map,
              onEvent: onEvent,
            ),
            Positioned.fill(
              child: AppSheetScaffold(
                sheet: homeModel.sheet,
                snapPoints: homeModel.map.snapPoints,
                contentBuilder: (context, _, scrollController) {
                  return _buildTripSheetContent(
                    context,
                    state,
                    tripUiState,
                    onEvent,
                  );
                },
              ),
            ),
          ],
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
        'HomeMapView: syncing TripUiState to ${nextState.name}.',
        name: 'HomeMapView',
      );
      tripUiCubit.transitionTo(nextState);
    }
  }

  void _logMapState(MapState mapState) {
    if (_lastMapState == mapState) {
      return;
    }
    log(
      'HomeMapView: map state updated (${mapState.summary()}).',
      name: 'HomeMapView',
    );
    _lastMapState = mapState;
  }

  TripUiState? _tripUiStateForRequest(ClientRequestRideState state) {
    switch (state.requestStatus) {
      case ClientRequestStatus.requesting:
        return const RequestSubmittingState();
      case ClientRequestStatus.searching:
        return const MatchingSearchingState();
      case ClientRequestStatus.assigned:
        return const AssignedPendingState();
      case ClientRequestStatus.failed:
        return const MatchFailedState();
      case ClientRequestStatus.cancelledByClient:
        return const CanceledState();
      case ClientRequestStatus.cancelledByDriver:
        return const DriverCanceledState();
      case ClientRequestStatus.notAttended:
      case ClientRequestStatus.noShow:
        return const CanceledState();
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
    ValueChanged<UiEvent> onEvent,
  ) {
    final kind = _sheetBodyKind(tripUiState);
    final fallback = _buildMapStatusView(context, state, onEvent);
    if (fallback != null && _shouldShowMapFallback(kind)) {
      return fallback;
    }
    return _sheetBodyBuilder.build(
      context: context,
      kind: kind,
      tripUiState: tripUiState,
      fields: SheetBodyFields(
        pickupQuery: formatCoordinateLabel(
          context,
          state.activeTrip?.pickup ?? state.pickupPoint,
        ),
        destinationQuery: formatCoordinateLabel(
          context,
          state.activeTrip?.dropoff ?? state.destinationPoint,
        ),
        isRequesting: state.isRequesting,
        isCancelling: state.isCancelling,
        tripTrackingData: TripTrackingSheetData(
          trip: state.activeTrip,
          driverProfile: state.driverProfile,
          vehicle: state.vehicle,
          driverDetailsStatus: state.driverDetailsStatus,
          canRequestExtension: state.canRequestExtension,
          isCancelling: state.isCancelling,
          cancelFailed: state.cancelFailed,
        ),
      ),
      onEvent: onEvent,
    );
  }

  Widget? _buildMapStatusView(
    BuildContext context,
    ClientRequestRideState state,
    ValueChanged<UiEvent> onEvent,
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
            onPressed: () => onEvent(const MapRetryTriggered()),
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
            onPressed: () => onEvent(const MapRetryTriggered()),
            variant: AppButtonVariant.secondary,
          ),
        );
      case ClientRequestMapStatus.ready:
        return null;
    }
  }

  SheetBodyKind _sheetBodyKind(TripUiState tripUiState) {
    return switch (tripUiState) {
      NoActiveTrip() => SheetBodyKind.idlePrompt,
      PickupSelectionState() => SheetBodyKind.pickupSelection,
      DestinationSelectionState() => SheetBodyKind.destinationSelection,
      TripPreviewState() => SheetBodyKind.tripPreview,
      RequestSubmittingState() ||
      MatchingSearchingState() ||
      MatchFailedState() ||
      CanceledState() ||
      DriverCanceledState() ||
      RecoveryRequiredState() =>
        SheetBodyKind.requestingTrip,
      AssignedPendingState() ||
      DriverEnRouteState() ||
      ArrivedAtPickupState() ||
      InTripState() ||
      ArrivedDestinationState() ||
      FinalizationWindowState() ||
      CompletedReceiptState() =>
        SheetBodyKind.activeTrip,
    };
  }

  bool _shouldShowMapFallback(SheetBodyKind kind) {
    return kind == SheetBodyKind.idlePrompt ||
        kind == SheetBodyKind.pickupSelection ||
        kind == SheetBodyKind.destinationSelection ||
        kind == SheetBodyKind.tripPreview;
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
