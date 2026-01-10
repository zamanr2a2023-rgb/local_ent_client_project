import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/home/home_model_mapper.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../../app/home/models/ui_event.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../../auth/presentation/bloc/session_state.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../../fleet/domain/use_cases/fetch_vehicle.dart';
import '../../../map/domain/entities/driver_location.dart';
import '../../../map/domain/entities/map_availability_reason.dart';
import '../../../map/domain/use_cases/get_map_availability.dart';
import '../../../map/domain/use_cases/load_available_drivers.dart';
import '../../../map/presentation/widgets/map_surface.dart';
import '../../../profiles/domain/entities/user_profile.dart';
import '../../../profiles/domain/use_cases/fetch_user_profile.dart';
import '../../../trips/domain/entities/extension_request_status.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_status.dart';
import '../../../trips/domain/use_cases/assign_driver.dart';
import '../../../trips/domain/use_cases/can_request_extension.dart';
import '../../../trips/domain/use_cases/cancel_trip_by_client.dart';
import '../../../trips/domain/use_cases/create_immediate_trip_request.dart';
import '../../../trips/domain/use_cases/request_trip_extension.dart';
import '../../../trips/domain/use_cases/trip_cancellation_exceptions.dart';
import '../../../trips/domain/use_cases/watch_trip.dart';
import '../../../../app/home/controller/trip_ui_state.dart';
import '../bloc/trip_ui_cubit.dart';
import '../mappers/trip_map_state_mapper.dart';
import '../mappers/trip_ui_state_mapper.dart';
import '../models/map_state.dart';
import '../widgets/home_sheet_scaffold.dart';
import '../widgets/sheet_body_builder.dart';
import '../models/driver_details_status.dart';
import '../models/sheet_body_kind.dart';
import '../widgets/sheets/trip_tracking_sheet.dart';

class ClientHomeScreen extends StatelessWidget {
  const ClientHomeScreen({super.key});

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
      child: const _ClientHomeView(),
    );
  }
}

class _ClientHomeView extends StatefulWidget {
  const _ClientHomeView();

  @override
  State<_ClientHomeView> createState() => _ClientHomeViewState();
}

class _ClientHomeViewState extends State<_ClientHomeView> {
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
        final pickupLabel = _formatCoordinateLabel(
          context,
          state.activeTrip?.pickup ?? _defaultPickup,
        );
        final destinationLabel = _formatCoordinateLabel(
          context,
          state.activeTrip?.dropoff ?? _defaultDestination,
        );
        final homeModel = deriveHomeModel(
          state: tripUiState,
          l10n: context.l10n,
          pickupLabel: pickupLabel,
          destinationLabel: destinationLabel,
          isRequesting: state.isRequesting,
          isCancelling: state.isCancelling,
        );
        final sheet = homeModel.mapOverlay.sheet;
        final mapState = _tripMapStateMapper.fromTripUiState(
          tripUiState: tripUiState,
          drivers: state.drivers,
          activeTrip: state.activeTrip,
          defaultCamera: _defaultCamera,
          fallbackPickup: _defaultPickup,
          fallbackDestination: _defaultDestination,
          routeColor: Theme.of(context).colorScheme.primary,
          pickupLabel: context.l10n.pickupLabel,
          destinationLabel: context.l10n.destinationLabel,
        );
        _logMapState(mapState);
        return MapSurface(
          cameraPosition: mapState.cameraPosition,
          markers: mapState.pins,
          polylines: mapState.routes,
          mapAvailable: state.mapStatus != ClientRequestMapStatus.error,
          overlay: sheet == null
              ? null
              : HomeSheetScaffold(
                  sheet: sheet,
                  contentBuilder: (context, activeSheet, scrollController) {
                    return _buildTripSheetContent(context, state, tripUiState);
                  },
                ),
          maxOverlayHeightFactor: homeModel.snapPoints.last,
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
        'ClientHomeView: syncing TripUiState to ${nextState.name}.',
        name: 'ClientHomeView',
      );
      tripUiCubit.transitionTo(nextState);
      return;
    }
  }

  void _logMapState(MapState mapState) {
    if (_lastMapState == mapState) {
      return;
    }
    log(
      'ClientHomeView: map state updated (${mapState.summary()}).',
      name: 'ClientHomeView',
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
  ) {
    final kind = _sheetBodyKind(tripUiState);
    final fallback = _buildMapStatusView(context, state);
    if (fallback != null && _shouldShowMapFallback(kind)) {
      return fallback;
    }
    return _sheetBodyBuilder.build(
      context: context,
      kind: kind,
      tripUiState: tripUiState,
      fields: SheetBodyFields(
        pickupQuery: _formatCoordinateLabel(
          context,
          state.activeTrip?.pickup ?? _defaultPickup,
        ),
        destinationQuery: _formatCoordinateLabel(
          context,
          state.activeTrip?.dropoff ?? _defaultDestination,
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
      onEvent: (event) => _handleUiEvent(context, state, event),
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

  void _handleUiEvent(
    BuildContext context,
    ClientRequestRideState state,
    UiEvent event,
  ) {
    log(
      'ClientHomeView: handling event ${event.runtimeType}.',
      name: 'ClientHomeView',
    );
    switch (event) {
      case PrimaryCtaTriggered(:final ctaId):
        _handlePrimaryCta(context, state, ctaId);
      case SheetActionTriggered(:final actionId):
        _handleSheetAction(context, state, actionId);
      case BannerActionTriggered():
      case BannerDismissed():
      case SheetDismissed():
      case MapOverlayDismissed():
        log(
          'ClientHomeView: ignoring unhandled event ${event.runtimeType}.',
          name: 'ClientHomeView',
        );
    }
  }

  void _handlePrimaryCta(
    BuildContext context,
    ClientRequestRideState state,
    String ctaId,
  ) {
    log(
      'ClientHomeView: primary cta triggered id=$ctaId.',
      name: 'ClientHomeView',
    );
    switch (ctaId) {
      case 'confirm-pickup':
        _confirmPickup(context);
      case 'confirm-destination':
        _confirmDestination(context);
      case 'request-ride':
        _requestTrip(context, state);
      case 'retry-request':
      case 'reset-request':
        _resetRequest(context);
      default:
        log(
          'ClientHomeView: unhandled primary cta $ctaId.',
          name: 'ClientHomeView',
        );
    }
  }

  void _handleSheetAction(
    BuildContext context,
    ClientRequestRideState state,
    String actionId,
  ) {
    log(
      'ClientHomeView: sheet action triggered id=$actionId.',
      name: 'ClientHomeView',
    );
    switch (actionId) {
      case 'cancel-pickup':
        _resetSelection(context);
      case 'back-to-pickup':
        _backToPickup(context);
      case 'back-to-destination':
        _backToDestination(context);
      case 'cancel-request':
        _cancelRequest(context, state);
      case 'confirm-cancel-trip':
        context.read<ClientRequestRideCubit>().cancelTrip();
      case 'request-extension':
        context.read<ClientRequestRideCubit>().requestExtension();
      case 'retry-driver-details':
        context.read<ClientRequestRideCubit>().reloadDriverDetails();
      default:
        log(
          'ClientHomeView: unhandled sheet action $actionId.',
          name: 'ClientHomeView',
        );
    }
  }

  void _confirmPickup(BuildContext context) {
    log(
      'ClientHomeView: confirm pickup selection.',
      name: 'ClientHomeView',
    );
    final tripUiCubit = context.read<TripUiCubit>();
    if (tripUiCubit.state is NoActiveTrip) {
      tripUiCubit.transitionTo(const PickupSelectionState());
    }
    tripUiCubit.transitionTo(const DestinationSelectionState());
  }

  void _confirmDestination(BuildContext context) {
    log(
      'ClientHomeView: confirm destination selection.',
      name: 'ClientHomeView',
    );
    context.read<TripUiCubit>().transitionTo(const TripPreviewState());
  }

  void _backToPickup(BuildContext context) {
    log(
      'ClientHomeView: back to pickup selection.',
      name: 'ClientHomeView',
    );
    context
        .read<TripUiCubit>()
        .transitionTo(const PickupSelectionState());
  }

  void _backToDestination(BuildContext context) {
    log(
      'ClientHomeView: back to destination selection.',
      name: 'ClientHomeView',
    );
    context
        .read<TripUiCubit>()
        .transitionTo(const DestinationSelectionState());
  }

  void _requestTrip(BuildContext context, ClientRequestRideState state) {
    log(
      'ClientHomeView: requesting trip from preview.',
      name: 'ClientHomeView',
    );
    context.read<TripUiCubit>().transitionTo(const RequestSubmittingState());
    context.read<ClientRequestRideCubit>().requestRide();
  }

  void _resetSelection(BuildContext context) {
    log(
      'ClientHomeView: resetting pickup selection.',
      name: 'ClientHomeView',
    );
    context.read<TripUiCubit>().transitionTo(const NoActiveTrip());
  }

  void _cancelRequest(
    BuildContext context,
    ClientRequestRideState state,
  ) {
    log(
      'ClientHomeView: cancelling request.',
      name: 'ClientHomeView',
    );
    if (state.activeTrip == null) {
      context.read<ClientRequestRideCubit>().resetRequest();
      context.read<TripUiCubit>().transitionTo(const NoActiveTrip());
      return;
    }
    context.read<ClientRequestRideCubit>().cancelTrip();
    context.read<TripUiCubit>().transitionTo(const CanceledState());
  }

  void _resetRequest(BuildContext context) {
    log(
      'ClientHomeView: resetting request flow.',
      name: 'ClientHomeView',
    );
    context.read<ClientRequestRideCubit>().resetRequest();
    context.read<TripUiCubit>().transitionTo(const NoActiveTrip());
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
String _formatCoordinateLabel(BuildContext context, GeoPoint point) {
  final latitude = formatDecimal(context, point.latitude, 4);
  final longitude = formatDecimal(context, point.longitude, 4);
  return '$latitude, $longitude';
}
