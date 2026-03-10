import '../entities/driver_tracking_permission_status.dart';
import '../../../trips/domain/entities/trip_state.dart';
import 'is_background_tracking_trip_state.dart';

class ShouldShareDriverLocation {
  const ShouldShareDriverLocation(this._isBackgroundTrackingTripState);

  final IsBackgroundTrackingTripState _isBackgroundTrackingTripState;

  bool call({
    required bool isAvailable,
    required TripState? tripState,
    required bool isAppInForeground,
    required bool canTrackInBackground,
    required DriverTrackingPermissionStatus permissionStatus,
  }) {
    final hasForegroundPermission =
        permissionStatus == DriverTrackingPermissionStatus.foregroundOnly ||
        permissionStatus == DriverTrackingPermissionStatus.alwaysGranted;
    if (!hasForegroundPermission) {
      return false;
    }
    if (isAppInForeground) {
      if (isAvailable) {
        return true;
      }
      return _isBackgroundTrackingTripState(tripState);
    }
    if (!canTrackInBackground) {
      return false;
    }
    return _isBackgroundTrackingTripState(tripState);
  }
}
