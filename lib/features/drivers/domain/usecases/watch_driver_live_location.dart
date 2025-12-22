import 'dart:developer';

import '../entities/driver_live_location.dart';
import '../repositories/drivers_repository.dart';

class WatchDriverLiveLocationUseCase {
  WatchDriverLiveLocationUseCase(this._repository);

  final DriversRepository _repository;

  Stream<DriverLiveLocation> execute(String driverId) {
    log(
      'Watching live location for driverId=$driverId.',
      name: 'WatchDriverLiveLocationUseCase',
    );
    return _repository.watchDriverLiveLocation(driverId).handleError(
      (error, stackTrace) {
        log(
          'Driver live location stream failed for driverId=$driverId.',
          name: 'WatchDriverLiveLocationUseCase',
          error: error,
          stackTrace: stackTrace,
        );
      },
    );
  }
}
