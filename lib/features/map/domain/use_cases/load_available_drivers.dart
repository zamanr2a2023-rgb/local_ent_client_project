import '../entities/driver_location.dart';
import '../repositories/map_repository.dart';

class LoadAvailableDriversUseCase {
  LoadAvailableDriversUseCase(this._repository);

  final MapRepository _repository;

  Future<List<DriverLocation>> call() {
    return _repository.fetchAvailableDrivers();
  }
}
