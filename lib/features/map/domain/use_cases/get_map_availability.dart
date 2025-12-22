import '../entities/map_availability.dart';
import '../repositories/map_availability_repository.dart';

class GetMapAvailabilityUseCase {
  GetMapAvailabilityUseCase(this._repository);

  final MapAvailabilityRepository _repository;

  Future<MapAvailability> call() {
    return _repository.fetchAvailability();
  }
}
