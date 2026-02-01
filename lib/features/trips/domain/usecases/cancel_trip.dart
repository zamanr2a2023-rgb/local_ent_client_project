import 'dart:developer' as developer;

import '../entities/trip_cancellation_actor.dart';
import '../entities/trip_cancellation_quote.dart';
import '../repositories/trip_repository.dart';

class CancelTrip {
  CancelTrip(this._tripRepository);

  final TripRepository _tripRepository;

  Future<void> call({
    required String tripId,
    required TripCancellationActor actor,
    required TripCancellationQuote quote,
    String? reason,
  }) async {
    if (actor == TripCancellationActor.driver &&
        (reason == null || reason.trim().isEmpty)) {
      throw ArgumentError('Motivo obrigatório para cancelamento do motorista.');
    }
    developer.log(
      'A cancelar viagem $tripId.',
      name: 'CancelTrip',
    );
    await _tripRepository.cancelTrip(
      tripId: tripId,
      actor: actor,
      type: quote.type,
      feeCents: quote.feeCents,
      reason: reason?.trim(),
    );
    developer.log(
      'Viagem $tripId cancelada com sucesso.',
      name: 'CancelTrip',
    );
  }
}
