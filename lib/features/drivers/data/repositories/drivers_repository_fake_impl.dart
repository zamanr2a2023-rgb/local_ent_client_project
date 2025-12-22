import 'dart:developer';

import '../../domain/entities/driver.dart';
import '../../domain/entities/driver_live_location.dart';
import '../../domain/repositories/drivers_repository.dart';
import '../datasources/drivers_fake_datasource.dart';

class DriversRepositoryFakeImpl implements DriversRepository {
  DriversRepositoryFakeImpl(this._dataSource);

  final DriversFakeDataSource _dataSource;

  @override
  Stream<List<Driver>> watchAvailableDrivers() {
    log('Subscribing to available drivers.',
        name: 'DriversRepositoryFakeImpl');
    return _dataSource.watchAvailableDrivers();
  }

  @override
  Stream<DriverLiveLocation> watchDriverLiveLocation(String driverId) {
    log(
      'Subscribing to live location for driverId=$driverId.',
      name: 'DriversRepositoryFakeImpl',
    );
    return _dataSource.watchDriverLiveLocation(driverId);
  }

  @override
  Future<void> setDriverAvailability({
    required String driverId,
    required bool isAvailable,
  }) async {
    log(
      'Updating availability for driverId=$driverId, isAvailable=$isAvailable.',
      name: 'DriversRepositoryFakeImpl',
    );
    await _dataSource.setDriverAvailability(
      driverId: driverId,
      isAvailable: isAvailable,
    );
  }
}
