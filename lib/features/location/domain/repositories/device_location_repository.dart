import '../entities/device_location.dart';

abstract class DeviceLocationRepository {
  Future<DeviceLocation> getCurrentLocation();
  Stream<DeviceLocation> watchLocation();
}
