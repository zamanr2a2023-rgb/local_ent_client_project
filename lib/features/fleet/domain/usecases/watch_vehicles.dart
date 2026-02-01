import '../entities/vehicle.dart';
import '../repositories/vehicle_repository.dart';

class WatchVehicles {
  WatchVehicles(this.repository);

  final VehicleRepository repository;

  Stream<List<Vehicle>> call() {
    return repository.watchVehicles();
  }
}
