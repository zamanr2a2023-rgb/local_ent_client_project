import '../entities/device_location.dart';

abstract class DeviceLocationRepository {
  Stream<DeviceLocation> watchLocation();
}
