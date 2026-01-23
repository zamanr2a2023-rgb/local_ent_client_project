import '../entities/vehicle.dart';

abstract class VehicleRepository {
  Future<Vehicle?> fetchVehicle(String vehicleId);

  Future<void> createVehicle(Vehicle vehicle);
}
