import 'dart:developer' as developer;

import '../entities/trip.dart';
import '../entities/trip_payment_status.dart';
import '../repositories/trip_repository.dart';

class RequestTripPaymentRetry {
  RequestTripPaymentRetry(this._tripRepository);

  final TripRepository _tripRepository;

  Future<void> call({
    required Trip trip,
    required String actorId,
  }) async {
    if (trip.payment.status != TripPaymentStatus.failed) {
      developer.log(
        'Pedido de reprocessamento ignorado para a viagem ${trip.id}.',
        name: 'RequestTripPaymentRetry',
      );
      throw StateError('Trip payment is not failed');
    }
    developer.log(
      'A pedir novo processamento de pagamento para a viagem ${trip.id}.',
      name: 'RequestTripPaymentRetry',
    );
    await _tripRepository.requestTripPaymentRetry(
      tripId: trip.id,
      actorId: actorId,
    );
  }
}
