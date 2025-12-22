import '../entities/driver.dart';
import '../entities/driver_live_location.dart';

abstract class DriversRepository {
  Stream<List<Driver>> watchAvailableDrivers();

  Stream<DriverLiveLocation> watchDriverLiveLocation(String driverId);

  Future<void> setDriverAvailability({
    required String driverId,
    required bool isAvailable,
  });
}
