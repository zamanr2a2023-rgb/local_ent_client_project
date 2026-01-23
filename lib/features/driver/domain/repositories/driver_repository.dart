import '../entities/driver_status.dart';

abstract class DriverRepository {
  Future<DriverStatus> fetchStatus();
}
