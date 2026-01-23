import 'dart:developer' as developer;

import '../entities/trip_state.dart';
import '../repositories/trip_repository.dart';

class AcceptAssignedTrip {
  const AcceptAssignedTrip(this._repository);

  final TripRepository _repository;

  Future<void> call({required String tripId}) async {
    developer.log(
      'A aceitar viagem $tripId.',
      name: 'AcceptAssignedTrip',
    );
    await _repository.updateTripStatus(
      tripId: tripId,
      state: TripState.driverAccepted,
    );
    await _repository.updateTripStatus(
      tripId: tripId,
      state: TripState.driverEnRoute,
    );
  }
}
