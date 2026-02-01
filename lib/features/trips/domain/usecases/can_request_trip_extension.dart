import '../entities/trip.dart';
import '../entities/trip_extension_status.dart';
import '../entities/trip_state.dart';
import '../services/trip_extension_window_policy.dart';

class CanRequestTripExtension {
  const CanRequestTripExtension(this._policy);

  final TripExtensionWindowPolicy _policy;

  bool call({
    required Trip trip,
    required DateTime now,
  }) {
    if (trip.state != TripState.extensionWindow) {
      return false;
    }
    if (trip.extensionRequest.status != TripExtensionStatus.none) {
      return false;
    }
    return _policy.isOpen(trip.timestamps.extensionWindowAt, now);
  }
}
