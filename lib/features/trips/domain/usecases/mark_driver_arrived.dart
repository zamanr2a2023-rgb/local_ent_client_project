import 'dart:developer' as developer;

import '../entities/trip_state.dart';
import 'transition_trip_state.dart';

class MarkDriverArrived {
  const MarkDriverArrived(this._transitionTripState);

  final TransitionTripState _transitionTripState;

  Future<void> call({required String tripId, required String driverId}) async {
    developer.log(
      'Motorista a marcar chegada em $tripId.',
      name: 'MarkDriverArrived',
    );
    await _transitionTripState(
      tripId: tripId,
      toState: TripState.driverArrived,
      actorId: driverId,
    );
  }
}
