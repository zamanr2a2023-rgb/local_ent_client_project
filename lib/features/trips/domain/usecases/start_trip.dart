import 'dart:developer' as developer;

import '../entities/trip_state.dart';
import 'transition_trip_state.dart';

class StartTrip {
  const StartTrip(this._transitionTripState);

  final TransitionTripState _transitionTripState;

  Future<void> call({required String tripId, required String driverId}) async {
    developer.log(
      'Motorista a iniciar viagem $tripId.',
      name: 'StartTrip',
    );
    await _transitionTripState(
      tripId: tripId,
      toState: TripState.inTrip,
      actorId: driverId,
    );
  }
}
