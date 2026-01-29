import '../entities/trip_state.dart';

class CanDriverCancelTrip {
  const CanDriverCancelTrip();

  static const Set<TripState> _cancellableStates = {
    TripState.driverAccepted,
    TripState.driverEnRoute,
    TripState.driverArrived,
  };

  bool call(TripState state) {
    return _cancellableStates.contains(state);
  }
}
