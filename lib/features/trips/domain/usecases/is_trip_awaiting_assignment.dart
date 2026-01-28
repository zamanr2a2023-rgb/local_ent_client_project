import '../entities/trip_state.dart';

class IsTripAwaitingAssignment {
  const IsTripAwaitingAssignment();

  bool call(TripState state) {
    switch (state) {
      case TripState.requested:
        return true;
      case TripState.driverAssigned:
      case TripState.driverAccepted:
      case TripState.driverDeclined:
      case TripState.driverEnRoute:
      case TripState.driverArrived:
      case TripState.inTrip:
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
      case TripState.completed:
      case TripState.chargeApplied:
        return false;
    }
  }
}
