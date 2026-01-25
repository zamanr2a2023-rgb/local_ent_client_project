import '../entities/trip_state.dart';

class IsActiveTripState {
  const IsActiveTripState();

  bool call(TripState state) {
    switch (state) {
      case TripState.driverAssigned:
      case TripState.driverAccepted:
      case TripState.driverEnRoute:
      case TripState.driverArrived:
      case TripState.inTrip:
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
        return true;
      case TripState.requested:
      case TripState.driverDeclined:
      case TripState.completed:
      case TripState.chargeApplied:
        return false;
    }
  }
}
