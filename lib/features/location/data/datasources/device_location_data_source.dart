import '../../domain/entities/device_location.dart';

abstract class DeviceLocationDataSource {
  Future<DeviceLocation> getCurrentLocation();
  Stream<DeviceLocation> watchLocation();
}
