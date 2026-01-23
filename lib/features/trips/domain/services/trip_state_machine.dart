import '../entities/trip_state.dart';

class TripStateMachine {
  const TripStateMachine();

  static const Map<TripState, Set<TripState>> _allowedTransitions = {
    TripState.requested: {TripState.driverAssigned},
    TripState.driverAssigned: {
      TripState.driverAccepted,
      TripState.driverDeclined,
    },
    TripState.driverAccepted: {TripState.driverEnRoute},
    TripState.driverEnRoute: {TripState.driverArrived},
    TripState.driverArrived: {TripState.inTrip},
    TripState.inTrip: {TripState.arrivedDestination},
    TripState.arrivedDestination: {TripState.extensionWindow},
    TripState.extensionWindow: {TripState.completed},
    TripState.completed: {TripState.chargeApplied},
    TripState.driverDeclined: {},
    TripState.chargeApplied: {},
  };

  bool canTransition(TripState from, TripState to) {
    if (from == to) {
      return false;
    }
    final allowed = _allowedTransitions[from] ?? const {};
    return allowed.contains(to);
  }

  bool isTerminal(TripState state) => state == TripState.chargeApplied;
}
