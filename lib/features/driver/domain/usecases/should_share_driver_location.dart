import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/domain/usecases/is_active_trip_state.dart';

class ShouldShareDriverLocation {
  const ShouldShareDriverLocation(this._isActiveTripState);

  final IsActiveTripState _isActiveTripState;

  bool call({
    required bool isAvailable,
    required TripState? tripState,
  }) {
    if (isAvailable) {
      return true;
    }
    if (tripState == null) {
      return false;
    }
    return _isActiveTripState(tripState);
  }
}
