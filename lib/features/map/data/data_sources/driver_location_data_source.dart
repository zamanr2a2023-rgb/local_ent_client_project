import '../../domain/entities/driver_location.dart';

abstract class DriverLocationDataSource {
  Future<List<DriverLocation>> fetchAvailableDrivers();
}
