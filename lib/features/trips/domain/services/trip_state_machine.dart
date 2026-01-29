import '../entities/trip_state.dart';
import '../entities/trip_payment_status.dart';

class TripStateMachine {
  const TripStateMachine();

  static const Map<TripState, Set<TripState>> _allowedTransitions = {
    TripState.requested: {
      TripState.driverAssignedWaitingAcceptance,
      TripState.noDriversAvailable,
    },
    TripState.driverAssignedWaitingAcceptance: {
      TripState.driverAccepted,
      TripState.driverDeclined,
      TripState.noDriversAvailable,
    },
    TripState.driverAccepted: {TripState.driverEnRoute},
    TripState.driverEnRoute: {TripState.driverArrived},
    TripState.driverArrived: {TripState.inTrip},
    TripState.inTrip: {TripState.arrivedDestination},
    TripState.arrivedDestination: {TripState.extensionWindow},
    TripState.extensionWindow: {TripState.completed},
    TripState.completed: {TripState.chargeApplied},
    TripState.driverDeclined: {
      TripState.driverAssignedWaitingAcceptance,
      TripState.noDriversAvailable,
    },
    TripState.noDriversAvailable: {},
    TripState.chargeApplied: {},
  };

  bool canTransition(TripState from, TripState to) {
    if (from == to) {
      return false;
    }
    final allowed = _allowedTransitions[from] ?? const {};
    return allowed.contains(to);
  }

  bool isTerminal(TripState state, {TripPaymentStatus? paymentStatus}) {
    if (paymentStatus == TripPaymentStatus.paid ||
        paymentStatus == TripPaymentStatus.failed) {
      return true;
    }
    return state == TripState.chargeApplied ||
        state == TripState.noDriversAvailable;
  }
}
