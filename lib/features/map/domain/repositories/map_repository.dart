import '../entities/driver_location.dart';

abstract class MapRepository {
  Future<List<DriverLocation>> fetchAvailableDrivers();
}
