import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../trips/domain/entities/trip_status.dart';
import '../../../../app/home/controller/trip_ui_state.dart';
import '../mappers/trip_ui_state_mapper.dart';

class TripUiCubit extends Cubit<TripUiState> {
  TripUiCubit({TripUiStateMapper? mapper})
      : _mapper = mapper ?? const TripUiStateMapper(),
        super(const NoActiveTrip());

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
    if (from == to) {
      return true;
    }

    if (to is RecoveryRequiredState) {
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
      emit(const RecoveryRequiredState());
      return;
    }

    log(
      'TripUiCubit: hydrated ${state.name} → ${next.name}.',
      name: 'TripUiCubit',
    );
    emit(next);
  }

  static const Map<TripUiState, Set<TripUiState>> _allowedTransitions = {
    NoActiveTrip(): {
      PickupSelectionState(),
    },
    PickupSelectionState(): {
      DestinationSelectionState(),
      NoActiveTrip(),
    },
    DestinationSelectionState(): {
      TripPreviewState(),
      PickupSelectionState(),
    },
    TripPreviewState(): {
      RequestSubmittingState(),
      DestinationSelectionState(),
      NoActiveTrip(),
    },
    RequestSubmittingState(): {
      MatchingSearchingState(),
      MatchFailedState(),
      CanceledState(),
    },
    MatchingSearchingState(): {
      AssignedPendingState(),
      MatchFailedState(),
      CanceledState(),
    },
    AssignedPendingState(): {
      DriverEnRouteState(),
      MatchFailedState(),
      CanceledState(),
      DriverCanceledState(),
    },
    DriverEnRouteState(): {
      ArrivedAtPickupState(),
      CanceledState(),
      DriverCanceledState(),
    },
    ArrivedAtPickupState(): {
      InTripState(),
      CanceledState(),
      DriverCanceledState(),
    },
    InTripState(): {
      ArrivedDestinationState(),
    },
    ArrivedDestinationState(): {
      FinalizationWindowState(),
    },
    FinalizationWindowState(): {
      CompletedReceiptState(),
    },
    CompletedReceiptState(): {
      NoActiveTrip(),
    },
    CanceledState(): {
      NoActiveTrip(),
    },
    DriverCanceledState(): {
      NoActiveTrip(),
    },
    MatchFailedState(): {
      NoActiveTrip(),
    },
    RecoveryRequiredState(): {
      NoActiveTrip(),
      PickupSelectionState(),
    },
  };
}
