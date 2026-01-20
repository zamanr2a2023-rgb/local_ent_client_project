import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/home/controller/home_trip_controller.dart';
import '../../../home/domain/entities/trip_preview.dart';
import '../../../home/domain/use_cases/build_trip_preview.dart';
import '../../../location/domain/usecases/get_latest_device_location.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../../trips/domain/entities/trip_status.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/use_cases/create_immediate_trip_request.dart';
import '../../../trips/domain/use_cases/assign_driver.dart';
import '../../../trips/domain/use_cases/watch_trip.dart';
import '../../../../app/home/controller/trip_ui_state.dart';
import '../mappers/trip_ui_state_mapper.dart';

class TripUiCubit extends Cubit<TripUiState> {
  TripUiCubit({
    TripUiStateMapper? mapper,
    required CreateImmediateTripRequestUseCase
    createImmediateTripRequestUseCase,
    required AssignDriverUseCase assignDriverUseCase,
    required WatchTripUseCase watchTripUseCase,
    required BuildTripPreviewUseCase buildTripPreviewUseCase,
    required CancellationPolicyService cancellationPolicyService,
    required GetLatestDeviceLocationUseCase getLatestDeviceLocationUseCase,
    required AppConfig appConfig,
  }) : _mapper = mapper ?? const TripUiStateMapper(),
       _createImmediateTripRequestUseCase = createImmediateTripRequestUseCase,
       _assignDriverUseCase = assignDriverUseCase,
       _watchTripUseCase = watchTripUseCase,
       _buildTripPreviewUseCase = buildTripPreviewUseCase,
       _cancellationPolicyService = cancellationPolicyService,
       _getLatestDeviceLocationUseCase = getLatestDeviceLocationUseCase,
       _appConfig = appConfig,
       super(const NoActiveTrip());

  final TripUiStateMapper _mapper;
  final CreateImmediateTripRequestUseCase _createImmediateTripRequestUseCase;
  final AssignDriverUseCase _assignDriverUseCase;
  final WatchTripUseCase _watchTripUseCase;
  final BuildTripPreviewUseCase _buildTripPreviewUseCase;
  final CancellationPolicyService _cancellationPolicyService;
  final GetLatestDeviceLocationUseCase _getLatestDeviceLocationUseCase;
  final AppConfig _appConfig;

  StreamSubscription<Trip>? _tripSubscription;
  String? _currentTripId;
  int _previewSequence = 0;
  Future<HomeTripCancellationPolicy?>? _policyLoadFuture;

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
    _emitHydration(_withActiveTrip(mapped, trip));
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
    log(
      'TripUiCubit: pickup point updated '
      'lat=${point.latitude} lng=${point.longitude}.',
      name: 'TripUiCubit',
    );

    final current = state;
    if (current is PickupSelectionState) {
      emit(
        PickupSelectionState(
          selectedPickup: point,
          selectedDestination: current.selectedDestination,
          activeTrip: current.activeTrip,
          previewRoute: current.previewRoute,
          previewEstimate: current.previewEstimate,
          previewCancellationPolicy: current.previewCancellationPolicy,
          isEstimating: current.isEstimating,
          isMockData: current.isMockData,
          followModeRevision: current.followModeRevision,
        ),
      );
    } else if (current is DestinationSelectionState) {
      emit(
        DestinationSelectionState(
          selectedPickup: point,
          selectedDestination: current.selectedDestination,
          activeTrip: current.activeTrip,
          previewRoute: current.previewRoute,
          previewEstimate: current.previewEstimate,
          previewCancellationPolicy: current.previewCancellationPolicy,
          isEstimating: current.isEstimating,
          isMockData: current.isMockData,
          followModeRevision: current.followModeRevision,
        ),
      );
    } else if (current is TripPreviewState) {
      emit(
        TripPreviewState(
          selectedPickup: point,
          selectedDestination: current.selectedDestination,
          activeTrip: current.activeTrip,
          previewRoute: current.previewRoute,
          previewEstimate: current.previewEstimate,
          previewCancellationPolicy: current.previewCancellationPolicy,
          isEstimating: current.isEstimating,
          isMockData: current.isMockData,
          followModeRevision: current.followModeRevision,
        ),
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
    log(
      'TripUiCubit: destination point updated '
      'lat=${point.latitude} lng=${point.longitude}.',
      name: 'TripUiCubit',
    );

    final current = state;
    if (current is PickupSelectionState) {
      emit(
        PickupSelectionState(
          selectedPickup: current.selectedPickup,
          selectedDestination: point,
          activeTrip: current.activeTrip,
          previewRoute: current.previewRoute,
          previewEstimate: current.previewEstimate,
          previewCancellationPolicy: current.previewCancellationPolicy,
          isEstimating: current.isEstimating,
          isMockData: current.isMockData,
          followModeRevision: current.followModeRevision,
        ),
      );
    } else if (current is DestinationSelectionState) {
      emit(
        DestinationSelectionState(
          selectedPickup: current.selectedPickup,
          selectedDestination: point,
          activeTrip: current.activeTrip,
          previewRoute: current.previewRoute,
          previewEstimate: current.previewEstimate,
          previewCancellationPolicy: current.previewCancellationPolicy,
          isEstimating: current.isEstimating,
          isMockData: current.isMockData,
          followModeRevision: current.followModeRevision,
        ),
      );
    } else if (current is TripPreviewState) {
      emit(
        TripPreviewState(
          selectedPickup: current.selectedPickup,
          selectedDestination: point,
          activeTrip: current.activeTrip,
          previewRoute: current.previewRoute,
          previewEstimate: current.previewEstimate,
          previewCancellationPolicy: current.previewCancellationPolicy,
          isEstimating: current.isEstimating,
          isMockData: current.isMockData,
          followModeRevision: current.followModeRevision,
        ),
      );
    }
    unawaited(_refreshPreviewData());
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
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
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
            previewRoute: current.previewRoute,
            previewEstimate: current.previewEstimate,
            previewCancellationPolicy: current.previewCancellationPolicy,
            isEstimating: current.isEstimating,
            isMockData: current.isMockData,
            followModeRevision: current.followModeRevision,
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
        followModeRevision: current.followModeRevision + 1,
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
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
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
      log('TripUiCubit: trip created tripId=${trip.id}.', name: 'TripUiCubit');
      startWatchingTrip(trip.id);
      hydrateFromTrip(trip);

      final assigned = await _assignDriverUseCase.execute(trip.id);
      log(
        'TripUiCubit: driver assigned tripId=${assigned.id}.',
        name: 'TripUiCubit',
      );
      hydrateFromTrip(assigned);
    } catch (error, stackTrace) {
      log(
        'TripUiCubit: failed to request ride.',
        name: 'TripUiCubit',
        error: error,
        stackTrace: stackTrace,
      );
      transitionTo(MatchFailedState(activeTrip: state.activeTrip));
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
            hydrateFromTrip(trip);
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
        emit(
          _withPreviewData(
            current,
            clearPreviewRoute: true,
            clearPreviewEstimate: true,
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

    emit(
      _withPreviewData(
        current,
        clearPreviewRoute: true,
        clearPreviewEstimate: true,
        isEstimating: true,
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
          isMockData: _appConfig.useMockData,
        ),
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
      emit(_withPreviewData(state, isEstimating: false));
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
        .then((policy) {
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

  TripUiState _withPreviewData(
    TripUiState current, {
    HomeTripRoute? previewRoute,
    HomeTripEstimate? previewEstimate,
    HomeTripCancellationPolicy? previewCancellationPolicy,
    bool? isEstimating,
    bool? isMockData,
    bool clearPreviewRoute = false,
    bool clearPreviewEstimate = false,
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
    final resolvedIsMockData = isMockData ?? current.isMockData;

    return switch (current) {
      PickupSelectionState() => PickupSelectionState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: current.activeTrip,
        previewRoute: resolvedPreviewRoute,
        previewEstimate: resolvedPreviewEstimate,
        previewCancellationPolicy: resolvedCancellationPolicy,
        isEstimating: resolvedIsEstimating,
        isMockData: resolvedIsMockData,
        followModeRevision: current.followModeRevision,
      ),
      DestinationSelectionState() => DestinationSelectionState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: current.activeTrip,
        previewRoute: resolvedPreviewRoute,
        previewEstimate: resolvedPreviewEstimate,
        previewCancellationPolicy: resolvedCancellationPolicy,
        isEstimating: resolvedIsEstimating,
        isMockData: resolvedIsMockData,
        followModeRevision: current.followModeRevision,
      ),
      TripPreviewState() => TripPreviewState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: current.activeTrip,
        previewRoute: resolvedPreviewRoute,
        previewEstimate: resolvedPreviewEstimate,
        previewCancellationPolicy: resolvedCancellationPolicy,
        isEstimating: resolvedIsEstimating,
        isMockData: resolvedIsMockData,
        followModeRevision: current.followModeRevision,
      ),
      RequestSubmittingState() => RequestSubmittingState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: current.activeTrip,
        previewRoute: resolvedPreviewRoute,
        previewEstimate: resolvedPreviewEstimate,
        previewCancellationPolicy: resolvedCancellationPolicy,
        isEstimating: resolvedIsEstimating,
        isMockData: resolvedIsMockData,
        followModeRevision: current.followModeRevision,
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
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
      ),
      DestinationSelectionState() => DestinationSelectionState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: activeTrip,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
      ),
      TripPreviewState() => TripPreviewState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: activeTrip,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
      ),
      RequestSubmittingState() => RequestSubmittingState(
        selectedPickup: current.selectedPickup,
        selectedDestination: current.selectedDestination,
        activeTrip: activeTrip,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        isMockData: current.isMockData,
        followModeRevision: current.followModeRevision,
      ),
      MatchingSearchingState() => MatchingSearchingState(
        activeTrip: activeTrip,
        followModeRevision: current.followModeRevision,
      ),
      AssignedPendingState() => AssignedPendingState(
        activeTrip: activeTrip,
        followModeRevision: current.followModeRevision,
      ),
      DriverEnRouteState() => DriverEnRouteState(
        activeTrip: activeTrip,
        followModeRevision: current.followModeRevision,
      ),
      ArrivedAtPickupState() => ArrivedAtPickupState(
        activeTrip: activeTrip,
        followModeRevision: current.followModeRevision,
      ),
      InTripState() => InTripState(
        activeTrip: activeTrip,
        followModeRevision: current.followModeRevision,
      ),
      ArrivedDestinationState() => ArrivedDestinationState(
        activeTrip: activeTrip,
        followModeRevision: current.followModeRevision,
      ),
      FinalizationWindowState() => FinalizationWindowState(
        activeTrip: activeTrip,
        followModeRevision: current.followModeRevision,
      ),
      CompletedReceiptState() => CompletedReceiptState(
        activeTrip: activeTrip,
        followModeRevision: current.followModeRevision,
      ),
      CanceledState() => CanceledState(
        activeTrip: activeTrip,
        followModeRevision: current.followModeRevision,
      ),
      DriverCanceledState() => DriverCanceledState(
        activeTrip: activeTrip,
        followModeRevision: current.followModeRevision,
      ),
      MatchFailedState() => MatchFailedState(
        activeTrip: activeTrip,
        followModeRevision: current.followModeRevision,
      ),
      RecoveryRequiredState() => RecoveryRequiredState(
        activeTrip: activeTrip,
        followModeRevision: current.followModeRevision,
      ),
      NoActiveTrip() => NoActiveTrip(
        followModeRevision: current.followModeRevision,
      ),
    };
  }

  TripUiState _resolveTransitionState(TripUiState next) {
    if (next.activeTrip != null || next is NoActiveTrip) {
      return next;
    }
    final currentActiveTrip = state.activeTrip;
    if (currentActiveTrip == null) {
      return next;
    }
    return _withActiveTrip(next, currentActiveTrip);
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
