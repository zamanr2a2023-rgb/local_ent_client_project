import 'dart:developer' as developer;

import '../entities/driver_location.dart';
import '../repositories/driver_location_repository.dart';

class WatchDriverLocation {
  WatchDriverLocation(this._repository);

  final DriverLocationRepository _repository;

  Stream<DriverLocation?> call(String driverId) {
    developer.log(
      'A iniciar observação de localização para $driverId.',
      name: 'WatchDriverLocation',
    );
    return _repository.watchLocation(driverId);
  }
}
