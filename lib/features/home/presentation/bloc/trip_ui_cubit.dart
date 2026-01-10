import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../trips/domain/entities/trip_status.dart';
import '../mappers/trip_ui_state_mapper.dart';
import 'trip_ui_state.dart';

class TripUiCubit extends Cubit<TripUiState> {
  TripUiCubit({TripUiStateMapper? mapper})
      : _mapper = mapper ?? const TripUiStateMapper(),
        super(TripUiState.noActiveTrip);

  final TripUiStateMapper _mapper;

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
      emit(TripUiState.recoveryRequired);
      return;
    }

    log(
      'TripUiCubit: transition ${state.name} → ${next.name}.',
      name: 'TripUiCubit',
    );
    emit(next);
  }

  bool canTransition(TripUiState from, TripUiState to) {
    if (from == to) {
      return true;
    }

    if (to == TripUiState.recoveryRequired) {
      return true;
    }

    final allowed = _allowedTransitions[from];
    return allowed != null && allowed.contains(to);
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
      emit(TripUiState.recoveryRequired);
      return;
    }

    log(
      'TripUiCubit: hydrated ${state.name} → ${next.name}.',
      name: 'TripUiCubit',
    );
    emit(next);
  }

  static const Map<TripUiState, Set<TripUiState>> _allowedTransitions = {
    TripUiState.noActiveTrip: {
      TripUiState.pickupSelection,
    },
    TripUiState.pickupSelection: {
      TripUiState.destinationSelection,
      TripUiState.noActiveTrip,
    },
    TripUiState.destinationSelection: {
      TripUiState.tripPreview,
      TripUiState.pickupSelection,
    },
    TripUiState.tripPreview: {
      TripUiState.requestSubmitting,
      TripUiState.destinationSelection,
      TripUiState.noActiveTrip,
    },
    TripUiState.requestSubmitting: {
      TripUiState.matchingSearching,
      TripUiState.matchFailed,
      TripUiState.canceled,
    },
    TripUiState.matchingSearching: {
      TripUiState.assignedPending,
      TripUiState.matchFailed,
      TripUiState.canceled,
    },
    TripUiState.assignedPending: {
      TripUiState.driverEnRoute,
      TripUiState.matchFailed,
      TripUiState.canceled,
      TripUiState.driverCanceled,
    },
    TripUiState.driverEnRoute: {
      TripUiState.arrivedAtPickup,
      TripUiState.canceled,
      TripUiState.driverCanceled,
    },
    TripUiState.arrivedAtPickup: {
      TripUiState.inTrip,
      TripUiState.canceled,
      TripUiState.driverCanceled,
    },
    TripUiState.inTrip: {
      TripUiState.arrivedDestination,
    },
    TripUiState.arrivedDestination: {
      TripUiState.finalizationWindow,
    },
    TripUiState.finalizationWindow: {
      TripUiState.completedReceipt,
    },
    TripUiState.completedReceipt: {
      TripUiState.noActiveTrip,
    },
    TripUiState.canceled: {
      TripUiState.noActiveTrip,
    },
    TripUiState.driverCanceled: {
      TripUiState.noActiveTrip,
    },
    TripUiState.matchFailed: {
      TripUiState.noActiveTrip,
    },
    TripUiState.recoveryRequired: {
      TripUiState.noActiveTrip,
      TripUiState.pickupSelection,
    },
  };
}
