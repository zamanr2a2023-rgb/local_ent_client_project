import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/home/controller/home_trip_controller.dart';
import '../../../../app/home/controller/trip_ui_state.dart';
import '../../../../app/home/models/driver_details_status.dart';
import '../../../../app/home/models/sheet_behavior_policy.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../../fleet/domain/use_cases/fetch_vehicle.dart';
import '../../../home/domain/entities/trip_preview.dart';
import '../../../home/domain/use_cases/build_trip_preview.dart';
import '../../../location/domain/usecases/get_latest_device_location.dart';
import '../../../map/domain/entities/driver_location.dart';
import '../../../map/domain/entities/map_availability_reason.dart';
import '../../../map/domain/use_cases/get_map_availability.dart';
import '../../../map/domain/use_cases/load_available_drivers.dart';
import '../../../profiles/domain/entities/user_profile.dart';
import '../../../profiles/domain/use_cases/fetch_user_profile.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../../trips/domain/entities/trip_status.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/repositories/trips_repository.dart';
import '../../../trips/domain/use_cases/assign_driver.dart';
import '../../../trips/domain/use_cases/can_request_extension.dart';
import '../../../trips/domain/use_cases/cancel_trip_by_client.dart';
import '../../../trips/domain/use_cases/create_immediate_trip_request.dart';
import '../../../trips/domain/use_cases/request_trip_extension.dart';
import '../../../trips/domain/use_cases/trip_cancellation_exceptions.dart';
import '../../../trips/domain/use_cases/watch_trip.dart';
import '../mappers/trip_ui_state_mapper.dart';

class TripUiCubit extends Cubit<TripUiState> {
  TripUiCubit({
    TripUiStateMapper? mapper,
    required GetMapAvailabilityUseCase getMapAvailabilityUseCase,
    required LoadAvailableDriversUseCase loadAvailableDriversUseCase,
    required CreateImmediateTripRequestUseCase
    createImmediateTripRequestUseCase,
    required AssignDriverUseCase assignDriverUseCase,
    required CancelTripByClientUseCase cancelTripByClientUseCase,
    required FetchUserProfileUseCase fetchUserProfileUseCase,
    required FetchVehicleUseCase fetchVehicleUseCase,
    required CanRequestExtensionUseCase canRequestExtensionUseCase,
    required RequestTripExtensionUseCase requestTripExtensionUseCase,
    required TripsRepository tripsRepository,
    required WatchTripUseCase watchTripUseCase,
    required BuildTripPreviewUseCase buildTripPreviewUseCase,
    required CancellationPolicyService cancellationPolicyService,
    required GetLatestDeviceLocationUseCase getLatestDeviceLocationUseCase,
    required AppConfig appConfig,
  }) : _mapper = mapper ?? const TripUiStateMapper(),
       _getMapAvailabilityUseCase = getMapAvailabilityUseCase,
       _loadAvailableDriversUseCase = loadAvailableDriversUseCase,
       _createImmediateTripRequestUseCase = createImmediateTripRequestUseCase,
       _assignDriverUseCase = assignDriverUseCase,
       _cancelTripByClientUseCase = cancelTripByClientUseCase,
       _fetchUserProfileUseCase = fetchUserProfileUseCase,
       _fetchVehicleUseCase = fetchVehicleUseCase,
       _canRequestExtensionUseCase = canRequestExtensionUseCase,
       _requestTripExtensionUseCase = requestTripExtensionUseCase,
       _tripsRepository = tripsRepository,
       _watchTripUseCase = watchTripUseCase,
       _buildTripPreviewUseCase = buildTripPreviewUseCase,
       _cancellationPolicyService = cancellationPolicyService,
       _getLatestDeviceLocationUseCase = getLatestDeviceLocationUseCase,
       _appConfig = appConfig,
       super(const NoActiveTrip());

  final TripUiStateMapper _mapper;
  final GetMapAvailabilityUseCase _getMapAvailabilityUseCase;
  final LoadAvailableDriversUseCase _loadAvailableDriversUseCase;
  final CreateImmediateTripRequestUseCase _createImmediateTripRequestUseCase;
  final AssignDriverUseCase _assignDriverUseCase;
  final CancelTripByClientUseCase _cancelTripByClientUseCase;
  final FetchUserProfileUseCase _fetchUserProfileUseCase;
  final FetchVehicleUseCase _fetchVehicleUseCase;
  final CanRequestExtensionUseCase _canRequestExtensionUseCase;
  final RequestTripExtensionUseCase _requestTripExtensionUseCase;
  final TripsRepository _tripsRepository;
  final WatchTripUseCase _watchTripUseCase;
  final BuildTripPreviewUseCase _buildTripPreviewUseCase;
  final CancellationPolicyService _cancellationPolicyService;
  final GetLatestDeviceLocationUseCase _getLatestDeviceLocationUseCase;
  final AppConfig _appConfig;

  StreamSubscription<Trip>? _tripSubscription;
  String? _currentTripId;
  int _previewSequence = 0;
  Future<HomeTripCancellationPolicy?>? _policyLoadFuture;
  String? _clientId;

  Future<void> load({required String clientId}) async {
    _clientId = clientId;
    log('TripUiCubit: loading map state.', name: 'TripUiCubit');
    emit(
      _withRequestData(
        state,
        mapStatus: TripUiMapStatus.loading,
        mapFailureReason: null,
        drivers: const [],
        driverProfile: null,
        vehicle: null,
        driverDetailsStatus: DriverDetailsStatus.idle,
        canRequestExtension: false,
        isCancelling: false,
        cancelFailed: false,
      ),
    );
    await _loadMapAndDrivers();
  }

  Future<void> reloadDrivers() async {
    log('TripUiCubit: reloading drivers.', name: 'TripUiCubit');
    emit(
      _withRequestData(
        state,
        mapStatus: TripUiMapStatus.loading,
        mapFailureReason: null,
      ),
    );
    await _loadMapAndDrivers();
  }

  Future<void> _loadMapAndDrivers() async {
    try {
      final availability = await _getMapAvailabilityUseCase.call();
      if (!availability.isAvailable) {
        log('TripUiCubit: map unavailable.', name: 'TripUiCubit');
        emit(
          _withRequestData(
            state,
            mapStatus: TripUiMapStatus.error,
            mapFailureReason: availability.reason,
          ),
        );
        return;
      }
      final drivers = await _loadAvailableDriversUseCase.call();
      if (drivers.isEmpty) {
        log('TripUiCubit: no drivers available.', name: 'TripUiCubit');
        emit(
          _withRequestData(
            state,
            mapStatus: TripUiMapStatus.empty,
            drivers: const [],
            mapFailureReason: null,
          ),
        );
        return;
      }
      emit(
        _withRequestData(
          state,
          mapStatus: TripUiMapStatus.ready,
          drivers: drivers,
          mapFailureReason: null,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'TripUiCubit: failed to load map data.',
        name: 'TripUiCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(_withRequestData(state, mapStatus: TripUiMapStatus.error));
    }
  }

  Future<Trip?> hydrateActiveTrip() async {
    final clientId = _clientId;
    if (clientId == null) {
      return null;
    }

    try {
      final trips = await _tripsRepository.fetchTrips();
      final active = trips
          .where(
            (trip) =>
                trip.riderId == clientId && !_isTerminalStatus(trip.status),
          )
          .toList();
      if (active.isEmpty) {
        return null;
      }
      active.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      final trip = active.first;

      log(
        'TripUiCubit: hydrating from active trip tripId=${trip.id}.',
        name: 'TripUiCubit',
      );
      hydrateFromTrip(trip);
      emit(
        _withRequestData(
          state,
          driverDetailsStatus: DriverDetailsStatus.loading,
          canRequestExtension: _canRequestExtensionUseCase.execute(trip),
          isCancelling: false,
          cancelFailed: false,
        ),
      );

      startWatchingTrip(trip.id);
      unawaited(_loadDriverDetails(trip));
      return trip;
    } catch (error, stackTrace) {
      log(
        'TripUiCubit: hydrateActiveTrip failed.',
        name: 'TripUiCubit',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  bool _isTerminalStatus(TripStatus status) {
    return status == TripStatus.finalized ||
        status == TripStatus.charged ||
        status == TripStatus.cancelledByClient ||
        status == TripStatus.cancelledByDriver ||
        status == TripStatus.noShow ||
        status == TripStatus.declined;
  }

  void hydrateFromStatus(TripStatus? status) {
    final mapped = _mapper.fromStatus(status);
    final hydrated = _withActiveTrip(
      mapped,
      status == null ? null : state.activeTrip,
    );
    log(
      'TripUiCubit: mapped domain status ${status?.name ?? 'none'} → ${mapped.name}.',
      name: 'TripUiCubit',
    );
    _emitHydration(hydrated);
  }

  void hydrateFromTrip(Trip trip) {
    final mapped = _mapper.fromStatus(trip.status);
    log(
      'TripUiCubit: hydrating from trip tripId=${trip.id} status=${trip.status.name}.',
      name: 'TripUiCubit',
    );
    final hydrated = _withActiveTrip(mapped, trip);
    final enriched = _withRequestData(
      hydrated,
      canRequestExtension: _canRequestExtensionUseCase.execute(trip),
      isCancelling: false,
      cancelFailed: false,
    );
    _emitHydration(enriched);
    unawaited(_loadDriverDetails(trip));
  }

  void applyTripUpdate(Trip trip) {
    final mapped = _mapper.fromStatus(trip.status);
    final updated = _withActiveTrip(mapped, trip);
    final enriched = _withRequestData(
      updated,
      canRequestExtension: _canRequestExtensionUseCase.execute(trip),
      isCancelling: false,
      cancelFailed: false,
    );
    transitionTo(enriched);
    unawaited(_loadDriverDetails(trip));
  }

  void transitionTo(TripUiState next) {
    final resolvedNext = _resolveTransitionState(next);
    if (state == resolvedNext) {
      return;
    }

    if (!canTransition(state, resolvedNext)) {
      log(
        'TripUiCubit: invalid transition ${state.name} → ${resolvedNext.name}, '
        'forcing recoveryRequired.',
        name: 'TripUiCubit',
      );
      emit(const RecoveryRequiredState());
      return;
    }

    log(
      'TripUiCubit: transition ${state.name} → ${resolvedNext.name}.',
      name: 'TripUiCubit',
    );
    if (resolvedNext is MatchingSearchingState) {
      final allowedSnaps = SheetBehaviorPolicy.allowedSnapPointsFor(
        resolvedNext,
      );
      final currentSnap = SheetBehaviorPolicy.defaultSnapFor(resolvedNext);
      log(
        'TripUiCubit: MatchingSearchingState entered '
        'allowedSnaps=[${allowedSnaps.map((snap) => snap.toStringAsFixed(2)).join(', ')}] '
        'currentSnap=${currentSnap.toStringAsFixed(2)}.',
        name: 'TripUiCubit',
      );
    }
    emit(resolvedNext);
  }

  bool canTransition(TripUiState from, TripUiState to) {
    if (from.runtimeType == to.runtimeType) {
      return true;
    }

    if (to is RecoveryRequiredState) {
      return true;
    }

    final allowed = _allowedTransitions[from.runtimeType];
    return allowed != null && allowed.contains(to.runtimeType);
  }

  void _emitHydration(TripUiState next) {
    final resolvedNext = _resolveTransitionState(next);
    if (state == resolvedNext) {
      return;
    }

    if (!canTransition(state, resolvedNext)) {
      log(
        'TripUiCubit: hydration transition ${state.name} → ${resolvedNext.name} '
        'not in local map, honoring authoritative update.',
        name: 'TripUiCubit',
      );
      emit(resolvedNext);
      return;
    }

    log(
      'TripUiCubit: hydrated ${state.name} → ${resolvedNext.name}.',
      name: 'TripUiCubit',
    );
    emit(resolvedNext);
  }

  void updatePickupPoint(GeoPoint point) {
    final current = state;
    TripUiState? next;
    if (current is PickupSelectionState) {
      next = PickupSelectionState(
        selectedPickup: point,
        selectedDestination: current.selectedDestination,
        activeTrip: current.activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: false,
        pickupLabel: '',
        destinationLabel: current.destinationLabel,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        previewEstimateFailed: current.previewEstimateFailed,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      );
    } else if (current is DestinationSelectionState) {
      next = DestinationSelectionState(
        selectedPickup: point,
        selectedDestination: current.selectedDestination,
        activeTrip: current.activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: false,
        pickupLabel: '',
        destinationLabel: current.destinationLabel,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        previewEstimateFailed: current.previewEstimateFailed,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      );
    } else if (current is TripPreviewState) {
      next = TripPreviewState(
        selectedPickup: point,
        selectedDestination: current.selectedDestination,
        activeTrip: current.activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: false,
        pickupLabel: '',
        destinationLabel: current.destinationLabel,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        previewEstimateFailed: current.previewEstimateFailed,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      );
    }

    log(
      'TripUiCubit: pickup point draft update '
      'state=${current.name} lat=${point.latitude} lng=${point.longitude}.',
      name: 'TripUiCubit',
    );
    if (next != null) {
      emit(next);
      log(
        'TripUiCubit: pickup point applied state=${next.name}.',
        name: 'TripUiCubit',
      );
    }
    unawaited(_refreshPreviewData());
  }

  Future<GeoPoint?> fetchLatestPickupPoint() async {
    log(
      'TripUiCubit: fetching latest device location.',
      name: 'TripUiCubit',
    );
    try {
      final location = await _getLatestDeviceLocationUseCase.execute();
      log(
        'TripUiCubit: latest device location resolved '
        'lat=${location.latitude} lng=${location.longitude}.',
        name: 'TripUiCubit',
      );
      return GeoPoint(
        latitude: location.latitude,
        longitude: location.longitude,
      );
    } catch (error, stackTrace) {
      log(
        'TripUiCubit: latest device location fetch failed.',
        name: 'TripUiCubit',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  void updateDestinationPoint(GeoPoint point) {
    final current = state;
    TripUiState? next;
    if (current is PickupSelectionState) {
      next = PickupSelectionState(
        selectedPickup: current.selectedPickup,
        selectedDestination: point,
        activeTrip: current.activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: '',
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        previewEstimateFailed: current.previewEstimateFailed,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      );
    } else if (current is DestinationSelectionState) {
      next = DestinationSelectionState(
        selectedPickup: current.selectedPickup,
        selectedDestination: point,
        activeTrip: current.activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: '',
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        previewEstimateFailed: current.previewEstimateFailed,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      );
    } else if (current is TripPreviewState) {
      next = TripPreviewState(
        selectedPickup: current.selectedPickup,
        selectedDestination: point,
        activeTrip: current.activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: '',
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        previewEstimateFailed: current.previewEstimateFailed,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      );
    }

    log(
      'TripUiCubit: destination point draft update '
      'state=${current.name} lat=${point.latitude} lng=${point.longitude}.',
      name: 'TripUiCubit',
    );
    if (next != null) {
      emit(next);
      log(
        'TripUiCubit: destination point applied state=${next.name}.',
        name: 'TripUiCubit',
      );
    }
    unawaited(_refreshPreviewData());
  }

  void updatePickupLabel(String label) {
    final resolved = label.trim();
    if (state.pickupLabel == resolved) {
      return;
    }
    final next = _withRequestData(state, pickupLabel: resolved);
    emit(next);
    log(
      'TripUiCubit: pickup label updated state=${next.name} label="$resolved".',
      name: 'TripUiCubit',
    );
  }

  void updateDestinationLabel(String label) {
    final resolved = label.trim();
    if (state.destinationLabel == resolved) {
      return;
    }
    final next = _withRequestData(state, destinationLabel: resolved);
    emit(next);
    log(
      'TripUiCubit: destination label updated '
      'state=${next.name} label="$resolved".',
      name: 'TripUiCubit',
    );
  }

  void setPickupLocating({required bool isLocating}) {
    if (state.isPickupLocating == isLocating) {
      return;
    }
    final next = _withRequestData(state, isPickupLocating: isLocating);
    emit(next);
    log(
      'TripUiCubit: pickup locating updated state=${next.name} '
      'isLocating=$isLocating.',
      name: 'TripUiCubit',
    );
  }

  void setPickupLocationFailed({required bool isFailed}) {
    if (state.isPickupLocationFailed == isFailed) {
      return;
    }
    final next = _withRequestData(state, isPickupLocationFailed: isFailed);
    emit(next);
    log(
      'TripUiCubit: pickup location failure updated state=${next.name} '
      'isFailed=$isFailed.',
      name: 'TripUiCubit',
    );
  }

  Future<void> requestExtension() async {
    final trip = state.activeTrip;
    if (trip == null || !state.canRequestExtension) {
      return;
    }
    log(
      'TripUiCubit: requesting extension tripId=${trip.id}.',
      name: 'TripUiCubit',
    );
    try {
      await _requestTripExtensionUseCase.execute(trip.id);
    } catch (error, stackTrace) {
      log(
        'TripUiCubit: extension request failed.',
        name: 'TripUiCubit',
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
    emit(_withRequestData(state, isCancelling: true, cancelFailed: false));
    try {
      await _cancelTripByClientUseCase.execute(trip.id);
      emit(_withRequestData(state, isCancelling: false, cancelFailed: false));
    } on TripCancellationNotAllowedException {
      emit(_withRequestData(state, isCancelling: false, cancelFailed: true));
    } catch (error, stackTrace) {
      log(
        'TripUiCubit: cancellation failed.',
        name: 'TripUiCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(_withRequestData(state, isCancelling: false, cancelFailed: true));
    }
  }

  Future<void> reloadDriverDetails() async {
    final trip = state.activeTrip;
    if (trip == null) {
      return;
    }
    await _loadDriverDetails(trip, forceRefresh: true);
  }

  void confirmPickup(GeoPoint pickupPoint) {
    log(
      'TripUiCubit: pickup confirmed, transitioning to destination selection.',
      name: 'TripUiCubit',
    );
    final current = state;
    final selectedDestination = current is PickupSelectionState
        ? current.selectedDestination
        : null;
    transitionTo(
      DestinationSelectionState(
        selectedPickup: pickupPoint,
        selectedDestination: selectedDestination,
        activeTrip: current.activeTrip,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        previewEstimateFailed: current.previewEstimateFailed,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
    );
  }

  void confirmDestination(GeoPoint destinationPoint) {
    log(
      'TripUiCubit: destination confirmed, transitioning to trip preview.',
      name: 'TripUiCubit',
    );
    final current = state;
    if (current is DestinationSelectionState) {
      final pickup = current.selectedPickup;
      if (pickup != null) {
        transitionTo(
          TripPreviewState(
            selectedPickup: pickup,
            selectedDestination: destinationPoint,
            activeTrip: current.activeTrip,
            pickupLabel: current.pickupLabel,
            destinationLabel: current.destinationLabel,
            previewRoute: current.previewRoute,
            previewEstimate: current.previewEstimate,
            previewCancellationPolicy: current.previewCancellationPolicy,
            isEstimating: current.isEstimating,
            previewEstimateFailed: current.previewEstimateFailed,
            isMockData: current.isMockData,
            followModeRevision: current.followModeRevision,
            mapRecenterRevision: current.mapRecenterRevision,
          ),
        );
      } else {
        log(
          'TripUiCubit: cannot confirm destination - pickup not selected.',
          name: 'TripUiCubit',
        );
      }
    }
  }

  void restoreFollowMode() {
    final current = state;
    if (current is! InTripState) {
      log(
        'TripUiCubit: restoreFollowMode ignored for state ${current.name}.',
        name: 'TripUiCubit',
      );
      return;
    }
    log('TripUiCubit: restoring follow mode.', name: 'TripUiCubit');
    transitionTo(
      InTripState(
        activeTrip: current.activeTrip,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        followModeRevision: current.followModeRevision + 1,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
    );
  }

  void recenterPreviewBounds() {
    final current = state;
    if (current is! TripPreviewState) {
      log(
        'TripUiCubit: recenterPreviewBounds ignored for state ${current.name}.',
        name: 'TripUiCubit',
      );
      return;
    }
    final nextRevision = current.mapRecenterRevision + 1;
    log(
      'TripUiCubit: recentering preview bounds revision=$nextRevision.',
      name: 'TripUiCubit',
    );
    transitionTo(
      TripPreviewState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: current.activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: nextRevision,
      ),
    );
  }

  Future<void> requestRide({required String clientId}) async {
    final current = state;
    if (current is! TripPreviewState) {
      log(
        'TripUiCubit: requestRide called from invalid state ${current.name}, expected tripPreview.',
        name: 'TripUiCubit',
      );
      return;
    }

    log(
      'TripUiCubit: requesting ride for clientId=$clientId.',
      name: 'TripUiCubit',
    );

    transitionTo(
      RequestSubmittingState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: current.activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        previewEstimateFailed: current.previewEstimateFailed,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
    );

    try {
      final trip = await _createImmediateTripRequestUseCase.execute(
        CreateImmediateTripRequest(
          clientId: clientId,
          pickup: current.selectedPickup,
          destination: current.selectedDestination,
        ),
      );
      log(
        'TripUiCubit: requestRide succeeded tripId=${trip.id}.',
        name: 'TripUiCubit',
      );
      startWatchingTrip(trip.id);
      applyTripUpdate(trip);

      final assigned = await _assignDriverUseCase.execute(trip.id);
      log(
        'TripUiCubit: driver assigned tripId=${assigned.id}.',
        name: 'TripUiCubit',
      );
      applyTripUpdate(assigned);
    } catch (error, stackTrace) {
      log(
        'TripUiCubit: failed to request ride.',
        name: 'TripUiCubit',
        error: error,
        stackTrace: stackTrace,
      );
      transitionTo(
        MatchFailedState(
          activeTrip: state.activeTrip,
          pickupLabel: state.pickupLabel,
          destinationLabel: state.destinationLabel,
        ),
      );
    }
  }

  void prepareTripPreview() {
    if (state.isEstimating) {
      return;
    }
    log('TripUiCubit: preparing trip preview.', name: 'TripUiCubit');
    unawaited(_refreshPreviewData());
  }

  void startWatchingTrip(String tripId) {
    if (_currentTripId == tripId) {
      log(
        'TripUiCubit: already watching trip $tripId, skipping.',
        name: 'TripUiCubit',
      );
      return;
    }

    log(
      'TripUiCubit: starting trip watch for tripId=$tripId.',
      name: 'TripUiCubit',
    );

    _tripSubscription?.cancel();
    _currentTripId = tripId;

    _tripSubscription = _watchTripUseCase
        .execute(tripId)
        .listen(
          (trip) {
            log(
              'TripUiCubit: received trip update tripId=${trip.id} status=${trip.status.name}.',
              name: 'TripUiCubit',
            );
            applyTripUpdate(trip);
          },
          onError: (error, stackTrace) {
            log(
              'TripUiCubit: trip watch failed for tripId=$tripId.',
              name: 'TripUiCubit',
              error: error,
              stackTrace: stackTrace,
            );
            emit(const RecoveryRequiredState());
          },
        );
    log(
      'TripUiCubit: trip watch subscription started for tripId=$tripId.',
      name: 'TripUiCubit',
    );
  }

  Future<void> _loadDriverDetails(
    Trip trip, {
    bool forceRefresh = false,
  }) async {
    final driverId = trip.driverId;
    if (driverId == null) {
      emit(
        _withRequestData(
          state,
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
      'TripUiCubit: loading driver details for tripId=${trip.id}.',
      name: 'TripUiCubit',
    );
    emit(
      _withRequestData(
        state,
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
        _withRequestData(
          state,
          driverProfile: driverProfile,
          vehicle: vehicle,
          driverDetailsStatus: DriverDetailsStatus.ready,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'TripUiCubit: driver details load failed.',
        name: 'TripUiCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        _withRequestData(
          state,
          driverDetailsStatus: DriverDetailsStatus.error,
        ),
      );
    }
  }

  void stopWatchingTrip() {
    if (_tripSubscription == null) {
      return;
    }

    log(
      'TripUiCubit: stopping trip watch for tripId=$_currentTripId.',
      name: 'TripUiCubit',
    );

    _tripSubscription?.cancel();
    _tripSubscription = null;
    _currentTripId = null;
  }

  Future<void> resetRequest() async {
    log('TripUiCubit: resetting request state.', name: 'TripUiCubit');
    stopWatchingTrip();
    emit(
      _withRequestData(
        state,
        driverProfile: null,
        vehicle: null,
        driverDetailsStatus: DriverDetailsStatus.idle,
        canRequestExtension: false,
        isCancelling: false,
        cancelFailed: false,
      ),
    );
    transitionTo(const NoActiveTrip());
  }

  Future<void> _refreshPreviewData() async {
    final current = state;
    if (current is! PickupSelectionState &&
        current is! DestinationSelectionState &&
        current is! TripPreviewState) {
      return;
    }

    final pickup = current.pickupPoint;
    final destination = current.destinationPoint;
    if (pickup == null || destination == null) {
      if (current.previewRoute != null ||
          current.previewEstimate != null ||
          current.isEstimating) {
        log(
          'TripUiCubit: clearing preview data '
          'pickup=${pickup != null} destination=${destination != null}.',
          name: 'TripUiCubit',
        );
        emit(
          _withPreviewData(
            current,
            clearPreviewRoute: true,
            clearPreviewEstimate: true,
            clearPreviewEstimateFailed: true,
            isEstimating: false,
          ),
        );
      }
      return;
    }

    final sequence = ++_previewSequence;
    log(
      'TripUiCubit: refreshing preview data sequence=$sequence.',
      name: 'TripUiCubit',
    );

    log(
      'TripUiCubit: preview estimation started '
      'pickup=${pickup.latitude},${pickup.longitude} '
      'destination=${destination.latitude},${destination.longitude}.',
      name: 'TripUiCubit',
    );
    emit(
      _withPreviewData(
        current,
        clearPreviewRoute: true,
        clearPreviewEstimate: true,
        isEstimating: true,
        previewEstimateFailed: false,
        isMockData: _appConfig.useMockData,
      ),
    );

    final policyFuture = _loadCancellationPolicyIfNeeded(current);

    try {
      final result = await _buildTripPreviewUseCase.execute(
        BuildTripPreviewRequest(pickup: pickup, destination: destination),
      );
      if (sequence != _previewSequence) {
        log(
          'TripUiCubit: dropping stale preview response sequence=$sequence current=$_previewSequence.',
          name: 'TripUiCubit',
        );
        return;
      }

      await policyFuture;

      final latest = state;
      if (latest.pickupPoint != pickup ||
          latest.destinationPoint != destination) {
        return;
      }

      emit(
        _withPreviewData(
          latest,
          previewRoute: result.route,
          previewEstimate: result.estimate,
          isEstimating: false,
          previewEstimateFailed: false,
          isMockData: _appConfig.useMockData,
        ),
      );
      log(
        'TripUiCubit: preview data applied sequence=$sequence.',
        name: 'TripUiCubit',
      );
    } catch (error, stackTrace) {
      log(
        'TripUiCubit: preview estimate failed.',
        name: 'TripUiCubit',
        error: error,
        stackTrace: stackTrace,
      );
      await policyFuture;
      if (sequence != _previewSequence) {
        return;
      }
      emit(
        _withPreviewData(
          state,
          isEstimating: false,
          previewEstimateFailed: true,
        ),
      );
    }
  }

  Future<HomeTripCancellationPolicy?> _loadCancellationPolicyIfNeeded(
    TripUiState current,
  ) async {
    if (current.previewCancellationPolicy != null) {
      return current.previewCancellationPolicy;
    }
    final existing = _policyLoadFuture;
    if (existing != null) {
      return existing;
    }
    _policyLoadFuture = _cancellationPolicyService
        .fetchPolicy()
        .then<HomeTripCancellationPolicy?>((policy) {
          log(
            'TripUiCubit: cancellation policy loaded for preview.',
            name: 'TripUiCubit',
          );
          emit(
            _withPreviewData(
              state,
              previewCancellationPolicy: policy,
            ),
          );
          return policy;
        })
        .catchError((error, stackTrace) {
          log(
            'TripUiCubit: cancellation policy load failed.',
            name: 'TripUiCubit',
            error: error,
            stackTrace: stackTrace,
          );
          return null;
        })
        .whenComplete(() {
          _policyLoadFuture = null;
        });
    return _policyLoadFuture!;
  }

  TripUiState _withRequestData(
    TripUiState current, {
    TripUiMapStatus? mapStatus,
    MapAvailabilityReason? mapFailureReason,
    List<DriverLocation>? drivers,
    UserProfile? driverProfile,
    Vehicle? vehicle,
    DriverDetailsStatus? driverDetailsStatus,
    bool? canRequestExtension,
    bool? isCancelling,
    bool? cancelFailed,
    bool? isPickupLocating,
    bool? isPickupLocationFailed,
    String? pickupLabel,
    String? destinationLabel,
  }) {
    final resolvedMapStatus = mapStatus ?? current.mapStatus;
    final resolvedFailureReason = mapFailureReason ?? current.mapFailureReason;
    final resolvedDrivers = drivers ?? current.drivers;
    final resolvedDriverProfile = driverProfile ?? current.driverProfile;
    final resolvedVehicle = vehicle ?? current.vehicle;
    final resolvedDriverDetailsStatus =
        driverDetailsStatus ?? current.driverDetailsStatus;
    final resolvedCanRequestExtension =
        canRequestExtension ?? current.canRequestExtension;
    final resolvedIsCancelling = isCancelling ?? current.isCancelling;
    final resolvedCancelFailed = cancelFailed ?? current.cancelFailed;
    final resolvedIsPickupLocating =
        isPickupLocating ?? current.isPickupLocating;
    final resolvedIsPickupLocationFailed =
        isPickupLocationFailed ?? current.isPickupLocationFailed;
    final resolvedPickupLabel = pickupLabel ?? current.pickupLabel;
    final resolvedDestinationLabel = destinationLabel ?? current.destinationLabel;

    return switch (current) {
      PickupSelectionState() => PickupSelectionState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: current.activeTrip,
        mapStatus: resolvedMapStatus,
        mapFailureReason: resolvedFailureReason,
        drivers: resolvedDrivers,
        driverProfile: resolvedDriverProfile,
        vehicle: resolvedVehicle,
        driverDetailsStatus: resolvedDriverDetailsStatus,
        canRequestExtension: resolvedCanRequestExtension,
        isCancelling: resolvedIsCancelling,
        cancelFailed: resolvedCancelFailed,
        isPickupLocating: resolvedIsPickupLocating,
        isPickupLocationFailed: resolvedIsPickupLocationFailed,
        pickupLabel: resolvedPickupLabel,
        destinationLabel: resolvedDestinationLabel,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        previewEstimateFailed: current.previewEstimateFailed,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      DestinationSelectionState() => DestinationSelectionState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: current.activeTrip,
        mapStatus: resolvedMapStatus,
        mapFailureReason: resolvedFailureReason,
        drivers: resolvedDrivers,
        driverProfile: resolvedDriverProfile,
        vehicle: resolvedVehicle,
        driverDetailsStatus: resolvedDriverDetailsStatus,
        canRequestExtension: resolvedCanRequestExtension,
        isCancelling: resolvedIsCancelling,
        cancelFailed: resolvedCancelFailed,
        isPickupLocating: resolvedIsPickupLocating,
        isPickupLocationFailed: resolvedIsPickupLocationFailed,
        pickupLabel: resolvedPickupLabel,
        destinationLabel: resolvedDestinationLabel,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        previewEstimateFailed: current.previewEstimateFailed,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      TripPreviewState() => TripPreviewState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: current.activeTrip,
        mapStatus: resolvedMapStatus,
        mapFailureReason: resolvedFailureReason,
        drivers: resolvedDrivers,
        driverProfile: resolvedDriverProfile,
        vehicle: resolvedVehicle,
        driverDetailsStatus: resolvedDriverDetailsStatus,
        canRequestExtension: resolvedCanRequestExtension,
        isCancelling: resolvedIsCancelling,
        cancelFailed: resolvedCancelFailed,
        isPickupLocating: resolvedIsPickupLocating,
        isPickupLocationFailed: resolvedIsPickupLocationFailed,
        pickupLabel: resolvedPickupLabel,
        destinationLabel: resolvedDestinationLabel,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        previewEstimateFailed: current.previewEstimateFailed,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      RequestSubmittingState() => RequestSubmittingState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: current.activeTrip,
        mapStatus: resolvedMapStatus,
        mapFailureReason: resolvedFailureReason,
        drivers: resolvedDrivers,
        driverProfile: resolvedDriverProfile,
        vehicle: resolvedVehicle,
        driverDetailsStatus: resolvedDriverDetailsStatus,
        canRequestExtension: resolvedCanRequestExtension,
        isCancelling: resolvedIsCancelling,
        cancelFailed: resolvedCancelFailed,
        isPickupLocating: resolvedIsPickupLocating,
        isPickupLocationFailed: resolvedIsPickupLocationFailed,
        pickupLabel: resolvedPickupLabel,
        destinationLabel: resolvedDestinationLabel,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        previewEstimateFailed: current.previewEstimateFailed,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      MatchingSearchingState() => MatchingSearchingState(
        activeTrip: current.activeTrip,
        mapStatus: resolvedMapStatus,
        mapFailureReason: resolvedFailureReason,
        drivers: resolvedDrivers,
        driverProfile: resolvedDriverProfile,
        vehicle: resolvedVehicle,
        driverDetailsStatus: resolvedDriverDetailsStatus,
        canRequestExtension: resolvedCanRequestExtension,
        isCancelling: resolvedIsCancelling,
        cancelFailed: resolvedCancelFailed,
        isPickupLocating: resolvedIsPickupLocating,
        isPickupLocationFailed: resolvedIsPickupLocationFailed,
        pickupLabel: resolvedPickupLabel,
        destinationLabel: resolvedDestinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      AssignedPendingState() => AssignedPendingState(
        activeTrip: current.activeTrip,
        mapStatus: resolvedMapStatus,
        mapFailureReason: resolvedFailureReason,
        drivers: resolvedDrivers,
        driverProfile: resolvedDriverProfile,
        vehicle: resolvedVehicle,
        driverDetailsStatus: resolvedDriverDetailsStatus,
        canRequestExtension: resolvedCanRequestExtension,
        isCancelling: resolvedIsCancelling,
        cancelFailed: resolvedCancelFailed,
        isPickupLocating: resolvedIsPickupLocating,
        isPickupLocationFailed: resolvedIsPickupLocationFailed,
        pickupLabel: resolvedPickupLabel,
        destinationLabel: resolvedDestinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      DriverEnRouteState() => DriverEnRouteState(
        activeTrip: current.activeTrip,
        mapStatus: resolvedMapStatus,
        mapFailureReason: resolvedFailureReason,
        drivers: resolvedDrivers,
        driverProfile: resolvedDriverProfile,
        vehicle: resolvedVehicle,
        driverDetailsStatus: resolvedDriverDetailsStatus,
        canRequestExtension: resolvedCanRequestExtension,
        isCancelling: resolvedIsCancelling,
        cancelFailed: resolvedCancelFailed,
        isPickupLocating: resolvedIsPickupLocating,
        isPickupLocationFailed: resolvedIsPickupLocationFailed,
        pickupLabel: resolvedPickupLabel,
        destinationLabel: resolvedDestinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      ArrivedAtPickupState() => ArrivedAtPickupState(
        activeTrip: current.activeTrip,
        mapStatus: resolvedMapStatus,
        mapFailureReason: resolvedFailureReason,
        drivers: resolvedDrivers,
        driverProfile: resolvedDriverProfile,
        vehicle: resolvedVehicle,
        driverDetailsStatus: resolvedDriverDetailsStatus,
        canRequestExtension: resolvedCanRequestExtension,
        isCancelling: resolvedIsCancelling,
        cancelFailed: resolvedCancelFailed,
        isPickupLocating: resolvedIsPickupLocating,
        isPickupLocationFailed: resolvedIsPickupLocationFailed,
        pickupLabel: resolvedPickupLabel,
        destinationLabel: resolvedDestinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      InTripState() => InTripState(
        activeTrip: current.activeTrip,
        mapStatus: resolvedMapStatus,
        mapFailureReason: resolvedFailureReason,
        drivers: resolvedDrivers,
        driverProfile: resolvedDriverProfile,
        vehicle: resolvedVehicle,
        driverDetailsStatus: resolvedDriverDetailsStatus,
        canRequestExtension: resolvedCanRequestExtension,
        isCancelling: resolvedIsCancelling,
        cancelFailed: resolvedCancelFailed,
        isPickupLocating: resolvedIsPickupLocating,
        isPickupLocationFailed: resolvedIsPickupLocationFailed,
        pickupLabel: resolvedPickupLabel,
        destinationLabel: resolvedDestinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      ArrivedDestinationState() => ArrivedDestinationState(
        activeTrip: current.activeTrip,
        mapStatus: resolvedMapStatus,
        mapFailureReason: resolvedFailureReason,
        drivers: resolvedDrivers,
        driverProfile: resolvedDriverProfile,
        vehicle: resolvedVehicle,
        driverDetailsStatus: resolvedDriverDetailsStatus,
        canRequestExtension: resolvedCanRequestExtension,
        isCancelling: resolvedIsCancelling,
        cancelFailed: resolvedCancelFailed,
        isPickupLocating: resolvedIsPickupLocating,
        isPickupLocationFailed: resolvedIsPickupLocationFailed,
        pickupLabel: resolvedPickupLabel,
        destinationLabel: resolvedDestinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      FinalizationWindowState() => FinalizationWindowState(
        activeTrip: current.activeTrip,
        mapStatus: resolvedMapStatus,
        mapFailureReason: resolvedFailureReason,
        drivers: resolvedDrivers,
        driverProfile: resolvedDriverProfile,
        vehicle: resolvedVehicle,
        driverDetailsStatus: resolvedDriverDetailsStatus,
        canRequestExtension: resolvedCanRequestExtension,
        isCancelling: resolvedIsCancelling,
        cancelFailed: resolvedCancelFailed,
        isPickupLocating: resolvedIsPickupLocating,
        isPickupLocationFailed: resolvedIsPickupLocationFailed,
        pickupLabel: resolvedPickupLabel,
        destinationLabel: resolvedDestinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      CompletedReceiptState() => CompletedReceiptState(
        activeTrip: current.activeTrip,
        mapStatus: resolvedMapStatus,
        mapFailureReason: resolvedFailureReason,
        drivers: resolvedDrivers,
        driverProfile: resolvedDriverProfile,
        vehicle: resolvedVehicle,
        driverDetailsStatus: resolvedDriverDetailsStatus,
        canRequestExtension: resolvedCanRequestExtension,
        isCancelling: resolvedIsCancelling,
        cancelFailed: resolvedCancelFailed,
        isPickupLocating: resolvedIsPickupLocating,
        isPickupLocationFailed: resolvedIsPickupLocationFailed,
        pickupLabel: resolvedPickupLabel,
        destinationLabel: resolvedDestinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      CanceledState() => CanceledState(
        activeTrip: current.activeTrip,
        mapStatus: resolvedMapStatus,
        mapFailureReason: resolvedFailureReason,
        drivers: resolvedDrivers,
        driverProfile: resolvedDriverProfile,
        vehicle: resolvedVehicle,
        driverDetailsStatus: resolvedDriverDetailsStatus,
        canRequestExtension: resolvedCanRequestExtension,
        isCancelling: resolvedIsCancelling,
        cancelFailed: resolvedCancelFailed,
        isPickupLocating: resolvedIsPickupLocating,
        isPickupLocationFailed: resolvedIsPickupLocationFailed,
        pickupLabel: resolvedPickupLabel,
        destinationLabel: resolvedDestinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      DriverCanceledState() => DriverCanceledState(
        activeTrip: current.activeTrip,
        mapStatus: resolvedMapStatus,
        mapFailureReason: resolvedFailureReason,
        drivers: resolvedDrivers,
        driverProfile: resolvedDriverProfile,
        vehicle: resolvedVehicle,
        driverDetailsStatus: resolvedDriverDetailsStatus,
        canRequestExtension: resolvedCanRequestExtension,
        isCancelling: resolvedIsCancelling,
        cancelFailed: resolvedCancelFailed,
        isPickupLocating: resolvedIsPickupLocating,
        isPickupLocationFailed: resolvedIsPickupLocationFailed,
        pickupLabel: resolvedPickupLabel,
        destinationLabel: resolvedDestinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      MatchFailedState() => MatchFailedState(
        activeTrip: current.activeTrip,
        mapStatus: resolvedMapStatus,
        mapFailureReason: resolvedFailureReason,
        drivers: resolvedDrivers,
        driverProfile: resolvedDriverProfile,
        vehicle: resolvedVehicle,
        driverDetailsStatus: resolvedDriverDetailsStatus,
        canRequestExtension: resolvedCanRequestExtension,
        isCancelling: resolvedIsCancelling,
        cancelFailed: resolvedCancelFailed,
        isPickupLocating: resolvedIsPickupLocating,
        isPickupLocationFailed: resolvedIsPickupLocationFailed,
        pickupLabel: resolvedPickupLabel,
        destinationLabel: resolvedDestinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      RecoveryRequiredState() => RecoveryRequiredState(
        activeTrip: current.activeTrip,
        mapStatus: resolvedMapStatus,
        mapFailureReason: resolvedFailureReason,
        drivers: resolvedDrivers,
        driverProfile: resolvedDriverProfile,
        vehicle: resolvedVehicle,
        driverDetailsStatus: resolvedDriverDetailsStatus,
        canRequestExtension: resolvedCanRequestExtension,
        isCancelling: resolvedIsCancelling,
        cancelFailed: resolvedCancelFailed,
        isPickupLocating: resolvedIsPickupLocating,
        isPickupLocationFailed: resolvedIsPickupLocationFailed,
        pickupLabel: resolvedPickupLabel,
        destinationLabel: resolvedDestinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      NoActiveTrip() => NoActiveTrip(
        activeTrip: current.activeTrip,
        mapStatus: resolvedMapStatus,
        mapFailureReason: resolvedFailureReason,
        drivers: resolvedDrivers,
        driverProfile: resolvedDriverProfile,
        vehicle: resolvedVehicle,
        driverDetailsStatus: resolvedDriverDetailsStatus,
        canRequestExtension: resolvedCanRequestExtension,
        isCancelling: resolvedIsCancelling,
        cancelFailed: resolvedCancelFailed,
        isPickupLocating: resolvedIsPickupLocating,
        isPickupLocationFailed: resolvedIsPickupLocationFailed,
        pickupLabel: resolvedPickupLabel,
        destinationLabel: resolvedDestinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
    };
  }

  TripUiState _withPreviewData(
    TripUiState current, {
    HomeTripRoute? previewRoute,
    HomeTripEstimate? previewEstimate,
    HomeTripCancellationPolicy? previewCancellationPolicy,
    bool? isEstimating,
    bool? previewEstimateFailed,
    bool? isMockData,
    bool clearPreviewRoute = false,
    bool clearPreviewEstimate = false,
    bool clearPreviewEstimateFailed = false,
    bool clearPreviewCancellationPolicy = false,
  }) {
    final resolvedPreviewRoute =
        clearPreviewRoute ? null : (previewRoute ?? current.previewRoute);
    final resolvedPreviewEstimate = clearPreviewEstimate
        ? null
        : (previewEstimate ?? current.previewEstimate);
    final resolvedCancellationPolicy = clearPreviewCancellationPolicy
        ? null
        : (previewCancellationPolicy ?? current.previewCancellationPolicy);
    final resolvedIsEstimating = isEstimating ?? current.isEstimating;
    final resolvedPreviewEstimateFailed =
        clearPreviewEstimateFailed
            ? false
            : (previewEstimateFailed ?? current.previewEstimateFailed);
    final resolvedIsMockData = isMockData ?? current.isMockData;

    return switch (current) {
      PickupSelectionState() => PickupSelectionState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: current.activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        previewRoute: resolvedPreviewRoute,
        previewEstimate: resolvedPreviewEstimate,
        previewCancellationPolicy: resolvedCancellationPolicy,
        isEstimating: resolvedIsEstimating,
        previewEstimateFailed: resolvedPreviewEstimateFailed,
        isMockData: resolvedIsMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      DestinationSelectionState() => DestinationSelectionState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: current.activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        previewRoute: resolvedPreviewRoute,
        previewEstimate: resolvedPreviewEstimate,
        previewCancellationPolicy: resolvedCancellationPolicy,
        isEstimating: resolvedIsEstimating,
        previewEstimateFailed: resolvedPreviewEstimateFailed,
        isMockData: resolvedIsMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      TripPreviewState() => TripPreviewState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: current.activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        previewRoute: resolvedPreviewRoute,
        previewEstimate: resolvedPreviewEstimate,
        previewCancellationPolicy: resolvedCancellationPolicy,
        isEstimating: resolvedIsEstimating,
        previewEstimateFailed: resolvedPreviewEstimateFailed,
        isMockData: resolvedIsMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      RequestSubmittingState() => RequestSubmittingState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: current.activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        previewRoute: resolvedPreviewRoute,
        previewEstimate: resolvedPreviewEstimate,
        previewCancellationPolicy: resolvedCancellationPolicy,
        isEstimating: resolvedIsEstimating,
        previewEstimateFailed: resolvedPreviewEstimateFailed,
        isMockData: resolvedIsMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      _ => current,
    };
  }

  TripUiState _withActiveTrip(TripUiState current, Trip? activeTrip) {
    return switch (current) {
      PickupSelectionState() => PickupSelectionState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        previewEstimateFailed: current.previewEstimateFailed,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      DestinationSelectionState() => DestinationSelectionState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        previewEstimateFailed: current.previewEstimateFailed,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      TripPreviewState() => TripPreviewState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      RequestSubmittingState() => RequestSubmittingState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      MatchingSearchingState() => MatchingSearchingState(
        activeTrip: activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      AssignedPendingState() => AssignedPendingState(
        activeTrip: activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      DriverEnRouteState() => DriverEnRouteState(
        activeTrip: activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      ArrivedAtPickupState() => ArrivedAtPickupState(
        activeTrip: activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      InTripState() => InTripState(
        activeTrip: activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      ArrivedDestinationState() => ArrivedDestinationState(
        activeTrip: activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      FinalizationWindowState() => FinalizationWindowState(
        activeTrip: activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      CompletedReceiptState() => CompletedReceiptState(
        activeTrip: activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      CanceledState() => CanceledState(
        activeTrip: activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      DriverCanceledState() => DriverCanceledState(
        activeTrip: activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      MatchFailedState() => MatchFailedState(
        activeTrip: activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      RecoveryRequiredState() => RecoveryRequiredState(
        activeTrip: activeTrip,
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
      NoActiveTrip() => NoActiveTrip(
        mapStatus: current.mapStatus,
        mapFailureReason: current.mapFailureReason,
        drivers: current.drivers,
        driverProfile: current.driverProfile,
        vehicle: current.vehicle,
        driverDetailsStatus: current.driverDetailsStatus,
        canRequestExtension: current.canRequestExtension,
        isCancelling: current.isCancelling,
        cancelFailed: current.cancelFailed,
        isPickupLocating: current.isPickupLocating,
        isPickupLocationFailed: current.isPickupLocationFailed,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        followModeRevision: current.followModeRevision,
        mapRecenterRevision: current.mapRecenterRevision,
      ),
    };
  }

  TripUiState _resolveTransitionState(TripUiState next) {
    final resolved = next.activeTrip != null || next is NoActiveTrip
        ? next
        : _withActiveTrip(next, state.activeTrip);
    return _inheritSharedFields(resolved, state);
  }

  TripUiState _inheritSharedFields(TripUiState target, TripUiState source) {
    return _withRequestData(
      target,
      mapStatus: source.mapStatus,
      mapFailureReason: source.mapFailureReason,
      drivers: source.drivers,
      driverProfile: source.driverProfile,
      vehicle: source.vehicle,
      driverDetailsStatus: source.driverDetailsStatus,
      canRequestExtension: target.canRequestExtension,
      isCancelling: target.isCancelling,
      cancelFailed: target.cancelFailed,
    );
  }

  static final Map<Type, Set<Type>> _allowedTransitions = {
    NoActiveTrip: {PickupSelectionState},
    PickupSelectionState: {DestinationSelectionState, NoActiveTrip},
    DestinationSelectionState: {TripPreviewState, PickupSelectionState},
    TripPreviewState: {
      RequestSubmittingState,
      DestinationSelectionState,
      NoActiveTrip,
    },
    RequestSubmittingState: {
      MatchingSearchingState,
      MatchFailedState,
      CanceledState,
    },
    MatchingSearchingState: {
      AssignedPendingState,
      MatchFailedState,
      CanceledState,
    },
    AssignedPendingState: {
      DriverEnRouteState,
      MatchFailedState,
      CanceledState,
      DriverCanceledState,
    },
    DriverEnRouteState: {
      ArrivedAtPickupState,
      CanceledState,
      DriverCanceledState,
    },
    ArrivedAtPickupState: {InTripState, CanceledState, DriverCanceledState},
    InTripState: {ArrivedDestinationState},
    ArrivedDestinationState: {FinalizationWindowState},
    FinalizationWindowState: {CompletedReceiptState},
    CompletedReceiptState: {NoActiveTrip},
    CanceledState: {NoActiveTrip},
    DriverCanceledState: {NoActiveTrip},
    MatchFailedState: {NoActiveTrip},
    RecoveryRequiredState: {NoActiveTrip, PickupSelectionState},
  };

  @override
  Future<void> close() {
    stopWatchingTrip();
    return super.close();
  }
}
