import '../entities/location_permission_status.dart';
import '../repositories/location_permission_repository.dart';

class GetLocationPermissionStatusUseCase {
  GetLocationPermissionStatusUseCase(this._repository);

  final LocationPermissionRepository _repository;

  Future<LocationPermissionStatus> call() {
    return _repository.getStatus();
  }
}
