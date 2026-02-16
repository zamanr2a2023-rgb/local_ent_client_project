import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/connectivity_failures.dart';
import '../../../../core/error/failure.dart';
import '../../../trips/domain/entities/trip_cancellation_actor.dart';
import '../../../trips/domain/entities/trip_cancellation_quote.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/domain/usecases/cancel_trip.dart';
import '../../../trips/domain/usecases/can_cancel_trip.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';

class CurrentTripActionState {
  const CurrentTripActionState({
    this.isCancelling = false,
    this.errorMessage,
    this.didCancel = false,
  });

  final bool isCancelling;
  final String? errorMessage;
  final bool didCancel;

  CurrentTripActionState copyWith({
    bool? isCancelling,
    String? errorMessage,
    bool? didCancel,
  }) {
    return CurrentTripActionState(
      isCancelling: isCancelling ?? this.isCancelling,
      errorMessage: errorMessage,
      didCancel: didCancel ?? this.didCancel,
    );
  }
}

class CurrentTripActionController
    extends StateNotifier<CurrentTripActionState> {
  CurrentTripActionController(this._cancelTrip, this._canCancelTrip)
    : super(const CurrentTripActionState());

  final CancelTrip _cancelTrip;
  final CanCancelTrip _canCancelTrip;

  Future<void> cancelTrip({
    required String tripId,
    required TripCancellationQuote quote,
    required TripState tripState,
  }) async {
    if (state.isCancelling) {
      return;
    }
    if (!_canCancelTrip(tripState)) {
      developer.log(
        'Cancelamento bloqueado no estado $tripState para a viagem $tripId.',
        name: 'CurrentTripActionController',
      );
      return;
    }
    developer.log(
      'Cliente a pedir cancelamento da viagem $tripId.',
      name: 'CurrentTripActionController',
    );
    state = state.copyWith(isCancelling: true, errorMessage: null);
    try {
      await _cancelTrip(
        tripId: tripId,
        actor: TripCancellationActor.client,
        quote: quote,
        reason: 'CLIENT_CANCELLED',
      );
      state = state.copyWith(isCancelling: false, didCancel: true);
    } catch (error) {
      developer.log(
        'Erro ao cancelar viagem $tripId: $error',
        name: 'CurrentTripActionController',
      );
      final isOfflineCriticalFailure =
          error is Failure &&
          error.code == ConnectivityFailures.criticalOperationOfflineCode;
      state = state.copyWith(
        isCancelling: false,
        errorMessage: isOfflineCriticalFailure
            ? 'Sem internet. Volte a tentar quando a ligação for retomada.'
            : error.toString(),
      );
    }
  }

  void clearOutcome() {
    state = state.copyWith(errorMessage: null, didCancel: false);
  }
}

final currentTripActionProvider =
    StateNotifierProvider<CurrentTripActionController, CurrentTripActionState>((
      ref,
    ) {
      return CurrentTripActionController(
        ref.watch(cancelTripProvider),
        ref.watch(canCancelTripProvider),
      );
    });
