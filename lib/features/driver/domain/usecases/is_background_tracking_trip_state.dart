import '../../../trips/domain/entities/trip_state.dart';

class IsBackgroundTrackingTripState {
  const IsBackgroundTrackingTripState();

  bool call(TripState? state) {
    if (state == null) {
      return false;
    }
    switch (state) {
      case TripState.driverAccepted:
      case TripState.driverEnRoute:
      case TripState.driverArrived:
      case TripState.inTrip:
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
        return true;
      case TripState.requested:
      case TripState.driverAssignedWaitingAcceptance:
      case TripState.driverDeclined:
      case TripState.noDriversAvailable:
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
      case TripState.completed:
      case TripState.chargeApplied:
        return false;
    }
  }
}
