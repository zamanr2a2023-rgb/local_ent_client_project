import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_cancellation_actor.dart';
import '../../../trips/domain/usecases/cancel_trip.dart';
import '../../../trips/domain/usecases/get_trip_cancellation_quote.dart';
import '../../../trips/domain/usecases/is_trip_awaiting_assignment.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';

class TripRequestCancellationState {
  const TripRequestCancellationState({
    this.isCancelling = false,
    this.didCancel = false,
    this.errorMessage,
  });

  final bool isCancelling;
  final bool didCancel;
  final String? errorMessage;

  TripRequestCancellationState copyWith({
    bool? isCancelling,
    bool? didCancel,
    String? errorMessage,
  }) {
    return TripRequestCancellationState(
      isCancelling: isCancelling ?? this.isCancelling,
      didCancel: didCancel ?? this.didCancel,
      errorMessage: errorMessage,
    );
  }
}

class TripRequestCancellationController
    extends StateNotifier<TripRequestCancellationState> {
  TripRequestCancellationController({
    required CancelTrip cancelTrip,
    required GetTripCancellationQuote getTripCancellationQuote,
    required IsTripAwaitingAssignment isTripAwaitingAssignment,
  }) : _cancelTrip = cancelTrip,
       _getTripCancellationQuote = getTripCancellationQuote,
       _isTripAwaitingAssignment = isTripAwaitingAssignment,
       super(const TripRequestCancellationState());

  final CancelTrip _cancelTrip;
  final GetTripCancellationQuote _getTripCancellationQuote;
  final IsTripAwaitingAssignment _isTripAwaitingAssignment;

  Future<void> cancelRequest(Trip trip) async {
    if (state.isCancelling) {
      return;
    }
    if (!_isTripAwaitingAssignment(trip.state)) {
      developer.log(
        'Cancelamento ignorado. Viagem ${trip.id} já atribuída.',
        name: 'TripRequestCancellationController',
      );
      return;
    }
    developer.log(
      'Cliente a cancelar pedido de viagem ${trip.id}.',
      name: 'TripRequestCancellationController',
    );
    state = state.copyWith(isCancelling: true, errorMessage: null);
    try {
      final quote = await _getTripCancellationQuote(trip);
      await _cancelTrip(
        tripId: trip.id,
        actor: TripCancellationActor.client,
        quote: quote,
        reason: 'CLIENT_CANCELLED_WAITING',
      );
      state = state.copyWith(isCancelling: false, didCancel: true);
    } catch (error) {
      developer.log(
        'Erro ao cancelar pedido ${trip.id}: $error',
        name: 'TripRequestCancellationController',
      );
      state = state.copyWith(
        isCancelling: false,
        errorMessage: error.toString(),
      );
    }
  }

  void clearOutcome() {
    state = state.copyWith(didCancel: false, errorMessage: null);
  }
}

final tripRequestCancellationProvider =
    StateNotifierProvider.autoDispose<
      TripRequestCancellationController,
      TripRequestCancellationState
    >((ref) {
      return TripRequestCancellationController(
        cancelTrip: ref.watch(cancelTripProvider),
        getTripCancellationQuote: ref.watch(getTripCancellationQuoteProvider),
        isTripAwaitingAssignment: ref.watch(isTripAwaitingAssignmentProvider),
      );
    });
