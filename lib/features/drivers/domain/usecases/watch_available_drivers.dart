import 'dart:developer';

import '../entities/driver.dart';
import '../repositories/drivers_repository.dart';

class WatchAvailableDriversUseCase {
  WatchAvailableDriversUseCase(this._repository);

  final DriversRepository _repository;

  Stream<List<Driver>> execute() {
    log('Watching available drivers.', name: 'WatchAvailableDriversUseCase');
    return _repository.watchAvailableDrivers().handleError(
      (error, stackTrace) {
        log(
          'Available drivers stream failed.',
          name: 'WatchAvailableDriversUseCase',
          error: error,
          stackTrace: stackTrace,
        );
      },
    );
  }
}
