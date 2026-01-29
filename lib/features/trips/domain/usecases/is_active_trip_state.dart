import '../entities/trip_state.dart';
import '../entities/trip_payment_status.dart';

class IsActiveTripState {
  const IsActiveTripState();

  bool call(TripState state, {TripPaymentStatus? paymentStatus}) {
    if (paymentStatus == TripPaymentStatus.paid ||
        paymentStatus == TripPaymentStatus.failed) {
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
      case TripState.completed:
      case TripState.chargeApplied:
      case TripState.noDriversAvailable:
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
        return false;
    }
  }
}
