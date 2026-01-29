import '../entities/trip_state.dart';

class CanCancelTrip {
  const CanCancelTrip();

  static const Set<TripState> _cancellableStates = {
    TripState.requested,
    TripState.driverAssignedWaitingAcceptance,
    TripState.driverAccepted,
    TripState.driverDeclined,
    TripState.driverEnRoute,
    TripState.driverArrived,
  };

  bool call(TripState state) {
    return _cancellableStates.contains(state);
  }
}
