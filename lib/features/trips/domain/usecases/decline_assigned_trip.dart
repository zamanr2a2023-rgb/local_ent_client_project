import 'dart:developer' as developer;

import '../entities/trip.dart';
import '../entities/trip_state.dart';
import '../repositories/trip_assignment_repository.dart';
import 'transition_trip_state.dart';

class DeclineAssignedTrip {
  const DeclineAssignedTrip(
    this._transitionTripState,
    this._assignmentRepository,
  );

  final TransitionTripState _transitionTripState;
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
    await _transitionTripState(
      tripId: trip.id,
      toState: TripState.driverDeclined,
      actorId: driverId,
      reason: reason,
    );
    await _assignmentRepository.reassignTrip(
      trip: trip,
      declinedDriverId: driverId,
      maxAttempts: maxAttempts,
    );
  }
}
