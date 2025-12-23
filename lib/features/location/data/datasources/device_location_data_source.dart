import '../../domain/entities/device_location.dart';

abstract class DeviceLocationDataSource {
  Stream<DeviceLocation> watchLocation();
}
