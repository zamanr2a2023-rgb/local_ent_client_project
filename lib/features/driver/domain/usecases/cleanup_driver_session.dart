import 'dart:developer' as developer;

import '../entities/driver_status.dart';
import '../repositories/driver_location_repository.dart';
import '../repositories/driver_status_store.dart';
import '../services/driver_location_sharing_coordinator.dart';

class CleanupDriverSession {
  CleanupDriverSession({
    required DriverStatusStore statusStore,
    required DriverLocationRepository locationRepository,
    required DriverLocationSharingCoordinator locationSharingCoordinator,
  })  : _statusStore = statusStore,
        _locationRepository = locationRepository,
        _locationSharingCoordinator = locationSharingCoordinator;

  final DriverStatusStore _statusStore;
  final DriverLocationRepository _locationRepository;
  final DriverLocationSharingCoordinator _locationSharingCoordinator;

  Future<void> call(String driverId) async {
    developer.log(
      'A limpar sessão do motorista $driverId.',
      name: 'CleanupDriverSession',
    );
    await _statusStore.saveStatus(
      driverId,
      const DriverStatus(isAvailable: false),
    );
    await _locationSharingCoordinator.stopAndReset();
    await _locationRepository.clearLocation(driverId);
  }
}
