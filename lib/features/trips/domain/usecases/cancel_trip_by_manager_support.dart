import 'dart:developer' as developer;

import '../repositories/trip_repository.dart';

class CancelTripByManagerSupport {
  const CancelTripByManagerSupport(this._repository);

  final TripRepository _repository;

  Future<void> call({required String tripId, required String reason}) {
    developer.log(
      'A cancelar viagem $tripId por suporte.',
      name: 'CancelTripByManagerSupport',
    );
    return _repository.cancelTripByManagerSupport(
      tripId: tripId,
      reason: reason,
    );
  }
}
