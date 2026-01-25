import '../entities/driver_location.dart';

abstract class DriverLocationRepository {
  Stream<DriverLocation?> watchLocation(String driverId);

  Future<void> updateLocation(String driverId, DriverLocation location);

  Future<void> clearLocation(String driverId);
}
