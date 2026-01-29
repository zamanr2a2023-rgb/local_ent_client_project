import 'dart:developer' as developer;

import '../entities/trip.dart';
import '../entities/trip_state.dart';
import 'transition_trip_state.dart';

class DeclineAssignedTrip {
  const DeclineAssignedTrip(this._transitionTripState);

  final TransitionTripState _transitionTripState;

  Future<void> call({
    required Trip trip,
    required String driverId,
    required String reason,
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
  }
}
