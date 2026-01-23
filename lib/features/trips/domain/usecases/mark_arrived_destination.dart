import 'dart:developer' as developer;

import '../entities/trip_state.dart';
import 'transition_trip_state.dart';

class MarkArrivedDestination {
  const MarkArrivedDestination(this._transitionTripState);

  final TransitionTripState _transitionTripState;

  Future<void> call({
    required String tripId,
    required String driverId,
  }) async {
    developer.log(
      'Motorista a marcar chegada ao destino para $tripId.',
      name: 'MarkArrivedDestination',
    );
    await _transitionTripState(
      tripId: tripId,
      toState: TripState.arrivedDestination,
      actorId: driverId,
    );
    await _transitionTripState(
      tripId: tripId,
      toState: TripState.extensionWindow,
      actorId: driverId,
    );
  }
}
