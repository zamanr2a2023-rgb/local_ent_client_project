import '../entities/trip_state.dart';

class IsTripAcceptedOrLater {
  const IsTripAcceptedOrLater();

  bool call(TripState state) {
    switch (state) {
      case TripState.driverAccepted:
      case TripState.driverEnRoute:
      case TripState.driverArrived:
      case TripState.inTrip:
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
      case TripState.completed:
      case TripState.chargeApplied:
        return true;
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
        return false;
      case TripState.requested:
      case TripState.driverAssignedWaitingAcceptance:
      case TripState.driverDeclined:
      case TripState.noDriversAvailable:
        return false;
    }
  }
}
