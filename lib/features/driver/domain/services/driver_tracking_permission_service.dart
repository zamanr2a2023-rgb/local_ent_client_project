import '../entities/driver_tracking_permission_status.dart';

abstract class DriverTrackingPermissionService {
  Future<DriverTrackingPermissionStatus> getStatus();

  Future<DriverTrackingPermissionStatus> requestForegroundPermission();

  Future<DriverTrackingPermissionStatus> requestAlwaysPermission();

  Future<bool> openAppSettings();

  Future<bool> openLocationSettings();
}
