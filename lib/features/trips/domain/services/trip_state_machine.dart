import '../entities/trip_state.dart';
import '../entities/trip_payment_status.dart';

class TripStateMachine {
  const TripStateMachine();

  static const Map<TripState, Set<TripState>> _allowedTransitions = {
    TripState.requested: {
      TripState.driverAssignedWaitingAcceptance,
      TripState.noDriversAvailable,
      TripState.cancelledByClient,
    },
    TripState.driverAssignedWaitingAcceptance: {
      TripState.driverAccepted,
      TripState.driverDeclined,
      TripState.cancelledByClient,
      TripState.cancelledByDriver,
      TripState.noShow,
    },
    TripState.driverAccepted: {
      TripState.driverEnRoute,
      TripState.cancelledByClient,
      TripState.cancelledByDriver,
      TripState.noShow,
    },
    TripState.driverEnRoute: {
      TripState.driverArrived,
      TripState.cancelledByClient,
      TripState.cancelledByDriver,
      TripState.noShow,
    },
    TripState.driverArrived: {
      TripState.inTrip,
      TripState.cancelledByClient,
      TripState.cancelledByDriver,
      TripState.noShow,
    },
    TripState.inTrip: {
      TripState.arrivedDestination,
      TripState.cancelledByDriver,
    },
    TripState.arrivedDestination: {
      TripState.completed,
      TripState.extensionWindow,
    },
    TripState.extensionWindow: {TripState.completed},
    TripState.completed: {TripState.chargeApplied},
    TripState.driverDeclined: {
      TripState.driverAssignedWaitingAcceptance,
      TripState.noDriversAvailable,
    },
    TripState.noDriversAvailable: {},
    TripState.cancelledByClient: {},
    TripState.cancelledByDriver: {},
    TripState.noShow: {},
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
        state == TripState.noDriversAvailable ||
        state == TripState.cancelledByClient ||
        state == TripState.cancelledByDriver ||
        state == TripState.noShow;
  }
}
