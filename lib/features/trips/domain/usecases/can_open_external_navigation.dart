import '../entities/trip_state.dart';

class CanOpenExternalNavigation {
  const CanOpenExternalNavigation();

  bool call(TripState state) {
    return state == TripState.driverAccepted ||
        state == TripState.driverEnRoute ||
        state == TripState.driverArrived ||
        state == TripState.inTrip;
  }
}
