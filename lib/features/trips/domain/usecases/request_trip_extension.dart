import 'dart:developer' as developer;

import '../entities/trip.dart';
import '../repositories/trip_repository.dart';
import 'can_request_trip_extension.dart';

class RequestTripExtension {
  RequestTripExtension(this._tripRepository, this._canRequestTripExtension);

  final TripRepository _tripRepository;
  final CanRequestTripExtension _canRequestTripExtension;

  Future<void> call({required Trip trip}) async {
    final canRequest = _canRequestTripExtension(
      trip: trip,
      now: DateTime.now(),
    );
    if (!canRequest) {
      developer.log(
        'Pedido de extensão inválido para a viagem ${trip.id}.',
        name: 'RequestTripExtension',
      );
      throw StateError('Extension request not allowed');
    }
    developer.log(
      'A solicitar extensão para a viagem ${trip.id}.',
      name: 'RequestTripExtension',
    );
    await _tripRepository.requestTripExtension(tripId: trip.id);
  }
}
