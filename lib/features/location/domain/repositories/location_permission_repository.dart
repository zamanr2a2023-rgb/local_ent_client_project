import '../entities/location_permission_status.dart';

abstract class LocationPermissionRepository {
  Future<LocationPermissionStatus> getStatus();

  Future<LocationPermissionStatus> requestPermission();

  Future<void> openAppSettings();
}
