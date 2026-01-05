import '../entities/vehicle.dart';

abstract class FleetRepository {
  Future<List<Vehicle>> fetchVehicles();
}
