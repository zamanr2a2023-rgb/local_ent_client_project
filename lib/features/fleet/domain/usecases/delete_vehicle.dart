import '../repositories/vehicle_repository.dart';

class DeleteVehicle {
  DeleteVehicle(this.repository);

  final VehicleRepository repository;

  Future<void> call(String vehicleId) {
    return repository.deleteVehicle(vehicleId);
  }
}
