import '../entities/vehicle.dart';
import '../entities/vehicle_update.dart';

abstract class VehicleRepository {
  Future<Vehicle?> fetchVehicle(String vehicleId);

  Future<void> createVehicle(Vehicle vehicle);

  Future<void> updateVehicle(VehicleUpdate update);

  Future<void> deleteVehicle(String vehicleId);

  Stream<List<Vehicle>> watchVehicles();
}
