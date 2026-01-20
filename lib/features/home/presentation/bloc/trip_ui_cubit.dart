import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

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
  }) : _mapper = mapper ?? const TripUiStateMapper(),
       _createImmediateTripRequestUseCase = createImmediateTripRequestUseCase,
       _assignDriverUseCase = assignDriverUseCase,
       _watchTripUseCase = watchTripUseCase,
       super(const NoActiveTrip());

  final TripUiStateMapper _mapper;
  final CreateImmediateTripRequestUseCase _createImmediateTripRequestUseCase;
  final AssignDriverUseCase _assignDriverUseCase;
  final WatchTripUseCase _watchTripUseCase;

  StreamSubscription<Trip>? _tripSubscription;
  String? _currentTripId;

  void hydrateFromStatus(TripStatus? status) {
    final mapped = _mapper.fromStatus(status);
    log(
      'TripUiCubit: mapped domain status ${status?.name ?? 'none'} → ${mapped.name}.',
      name: 'TripUiCubit',
    );
    _emitHydration(mapped);
  }

  void transitionTo(TripUiState next) {
    if (state == next) {
      return;
    }

    if (!canTransition(state, next)) {
      log(
        'TripUiCubit: invalid transition ${state.name} → ${next.name}, forcing recoveryRequired.',
        name: 'TripUiCubit',
      );
      emit(const RecoveryRequiredState());
      return;
    }

    log(
      'TripUiCubit: transition ${state.name} → ${next.name}.',
      name: 'TripUiCubit',
    );
    emit(next);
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
    if (state == next) {
      return;
    }

    if (!canTransition(state, next)) {
      log(
        'TripUiCubit: hydration transition ${state.name} → ${next.name} not allowed, forcing recoveryRequired.',
        name: 'TripUiCubit',
      );
      emit(const RecoveryRequiredState());
      return;
    }

    log(
      'TripUiCubit: hydrated ${state.name} → ${next.name}.',
      name: 'TripUiCubit',
    );
    emit(next);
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
          followModeRevision: current.followModeRevision,
        ),
      );
    } else if (current is DestinationSelectionState) {
      emit(
        DestinationSelectionState(
          selectedPickup: point,
          selectedDestination: current.selectedDestination,
          followModeRevision: current.followModeRevision,
        ),
      );
    } else if (current is TripPreviewState) {
      emit(
        TripPreviewState(
          selectedPickup: point,
          selectedDestination: current.selectedDestination,
          followModeRevision: current.followModeRevision,
        ),
      );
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
          followModeRevision: current.followModeRevision,
        ),
      );
    } else if (current is DestinationSelectionState) {
      emit(
        DestinationSelectionState(
          selectedPickup: current.selectedPickup,
          selectedDestination: point,
          followModeRevision: current.followModeRevision,
        ),
      );
    } else if (current is TripPreviewState) {
      emit(
        TripPreviewState(
          selectedPickup: current.selectedPickup,
          selectedDestination: point,
          followModeRevision: current.followModeRevision,
        ),
      );
    }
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
      InTripState(followModeRevision: current.followModeRevision + 1),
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

      final assigned = await _assignDriverUseCase.execute(trip.id);
      log(
        'TripUiCubit: driver assigned tripId=${assigned.id}.',
        name: 'TripUiCubit',
      );

      // Domain status will trigger hydration via hydrateFromStatus
      // This transition will be overridden by domain status update
      transitionTo(const MatchingSearchingState());
    } catch (error, stackTrace) {
      log(
        'TripUiCubit: failed to request ride.',
        name: 'TripUiCubit',
        error: error,
        stackTrace: stackTrace,
      );
      transitionTo(const MatchFailedState());
    }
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
            hydrateFromStatus(trip.status);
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
