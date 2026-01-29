import '../entities/trip_state.dart';

class TripStateMachine {
  const TripStateMachine();

  static const Map<TripState, Set<TripState>> _allowedTransitions = {
    TripState.requested: {
      TripState.driverAssignedWaitingAcceptance,
      TripState.noDriversAvailable,
      TripState.cancelledByClient,
      TripState.cancelledByDriver,
    },
    TripState.driverAssignedWaitingAcceptance: {
      TripState.driverAccepted,
      TripState.driverDeclined,
      TripState.noDriversAvailable,
      TripState.cancelledByClient,
      TripState.cancelledByDriver,
    },
    TripState.driverAccepted: {
      TripState.driverEnRoute,
      TripState.cancelledByClient,
      TripState.cancelledByDriver,
    },
    TripState.driverEnRoute: {
      TripState.driverArrived,
      TripState.cancelledByClient,
      TripState.cancelledByDriver,
    },
    TripState.driverArrived: {
      TripState.inTrip,
      TripState.cancelledByClient,
      TripState.cancelledByDriver,
      TripState.noShow,
    },
    TripState.inTrip: {TripState.arrivedDestination},
    TripState.arrivedDestination: {TripState.extensionWindow},
    TripState.extensionWindow: {TripState.completed},
    TripState.completed: {TripState.chargeApplied},
    TripState.driverDeclined: {
      TripState.driverAssignedWaitingAcceptance,
      TripState.noDriversAvailable,
      TripState.cancelledByClient,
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

  bool isTerminal(TripState state) =>
      state == TripState.chargeApplied ||
      state == TripState.noDriversAvailable ||
      state == TripState.cancelledByClient ||
      state == TripState.cancelledByDriver ||
      state == TripState.noShow;
}
