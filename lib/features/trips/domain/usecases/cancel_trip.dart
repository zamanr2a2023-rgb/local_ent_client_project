import 'dart:developer' as developer;

import '../entities/trip_state.dart';
import '../repositories/trip_repository.dart';

class CancelTrip {
  CancelTrip(this._tripRepository);

  final TripRepository _tripRepository;

  Future<void> call({
    required String tripId,
    String? reason,
  }) async {
    developer.log(
      'A cancelar viagem $tripId.',
      name: 'CancelTrip',
    );
    await _tripRepository.updateTripStatus(
      tripId: tripId,
      state: TripState.completed,
      reason: reason,
    );
    developer.log(
      'Viagem $tripId cancelada com sucesso.',
      name: 'CancelTrip',
    );
  }
}
