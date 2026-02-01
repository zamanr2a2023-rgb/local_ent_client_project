import 'dart:developer' as developer;

import '../entities/trip_state.dart';
import 'transition_trip_state.dart';

class AcceptAssignedTrip {
  const AcceptAssignedTrip(this._transitionTripState);

  final TransitionTripState _transitionTripState;

  Future<void> call({required String tripId, required String driverId}) async {
    developer.log(
      'A aceitar viagem $tripId.',
      name: 'AcceptAssignedTrip',
    );
    await _transitionTripState(
      tripId: tripId,
      toState: TripState.driverAccepted,
      actorId: driverId,
    );
    await _transitionTripState(
      tripId: tripId,
      toState: TripState.driverEnRoute,
      actorId: driverId,
    );
  }
}
