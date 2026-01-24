import '../entities/trip_state.dart';

class CanDriverCancelTrip {
  const CanDriverCancelTrip();

  bool call(TripState state) {
    switch (state) {
      case TripState.driverAccepted:
      case TripState.driverEnRoute:
      case TripState.driverArrived:
        return true;
      case TripState.requested:
      case TripState.driverAssigned:
      case TripState.driverDeclined:
      case TripState.inTrip:
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
      case TripState.completed:
      case TripState.chargeApplied:
        return false;
    }
  }
}
