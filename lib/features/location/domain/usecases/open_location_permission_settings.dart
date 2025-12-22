import '../repositories/location_permission_repository.dart';

class OpenLocationPermissionSettingsUseCase {
  OpenLocationPermissionSettingsUseCase(this._repository);

  final LocationPermissionRepository _repository;

  Future<void> call() {
    return _repository.openAppSettings();
  }
}
