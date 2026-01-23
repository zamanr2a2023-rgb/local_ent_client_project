import '../entities/driver_location.dart';

abstract class DriverDeviceLocationRepository {
  Future<DriverLocation> fetchCurrentLocation();

  Stream<DriverLocation> watchLocationUpdates({
    required int distanceThresholdMeters,
  });
}
