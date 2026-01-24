import '../entities/vehicle_update.dart';
import '../repositories/vehicle_repository.dart';

class UpdateVehicle {
  UpdateVehicle(this.repository);

  final VehicleRepository repository;

  Future<void> call(VehicleUpdate update) {
    return repository.updateVehicle(update);
  }
}
