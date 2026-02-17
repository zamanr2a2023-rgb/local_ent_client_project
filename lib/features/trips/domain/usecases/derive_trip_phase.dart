import '../entities/trip.dart';
import '../entities/trip_payment_status.dart';
import '../entities/trip_phase.dart';
import '../entities/trip_state.dart';

class DeriveTripPhase {
  const DeriveTripPhase();

  TripPhase call(Trip trip) {
    return fromState(trip.state, paymentStatus: trip.payment.status);
  }

  TripPhase fromState(
    TripState state, {
    TripPaymentStatus paymentStatus = TripPaymentStatus.none,
  }) {
    if ((state == TripState.arrivedDestination ||
            state == TripState.extensionWindow) &&
        (paymentStatus == TripPaymentStatus.paid ||
            paymentStatus == TripPaymentStatus.failed)) {
      return TripPhase.finalized;
    }
    switch (state) {
      case TripState.requested:
      case TripState.driverAssignedWaitingAcceptance:
      case TripState.driverDeclined:
        return TripPhase.pending;
      case TripState.driverAccepted:
      case TripState.driverEnRoute:
      case TripState.driverArrived:
      case TripState.inTrip:
        return TripPhase.inProgress;
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
        return TripPhase.postTripPendingPayment;
      case TripState.completed:
      case TripState.chargeApplied:
      case TripState.noDriversAvailable:
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
        return TripPhase.finalized;
    }
  }
}
