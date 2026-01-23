import 'dart:developer' as developer;

import '../entities/trip.dart';
import '../entities/trip_state.dart';
import '../repositories/trip_assignment_repository.dart';
import '../repositories/trip_repository.dart';

class DeclineAssignedTrip {
  const DeclineAssignedTrip(this._repository, this._assignmentRepository);

  final TripRepository _repository;
  final TripAssignmentRepository _assignmentRepository;

  Future<void> call({
    required Trip trip,
    required String driverId,
    required String reason,
    int maxAttempts = 3,
  }) async {
    developer.log(
      'A recusar viagem ${trip.id} pelo motorista $driverId.',
      name: 'DeclineAssignedTrip',
    );
    await _repository.updateTripStatus(
      tripId: trip.id,
      state: TripState.driverDeclined,
      reason: reason,
    );
    await _assignmentRepository.reassignTrip(
      trip: trip,
      declinedDriverId: driverId,
      maxAttempts: maxAttempts,
    );
  }
}
