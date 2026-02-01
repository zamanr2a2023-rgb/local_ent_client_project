import '../entities/trip_state.dart';

class CanNavigateToPickup {
  const CanNavigateToPickup();

  bool call(TripState state) {
    return state == TripState.driverAccepted ||
        state == TripState.driverEnRoute ||
        state == TripState.driverArrived;
  }
}
