import '../entities/driver_status.dart';

abstract class DriverStatusStore {
  Future<DriverStatus?> fetchStatus(String driverId);
  Future<void> saveStatus(String driverId, DriverStatus status);
}
