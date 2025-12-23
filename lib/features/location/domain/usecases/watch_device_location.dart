import 'dart:developer';

import '../entities/device_location.dart';
import '../repositories/device_location_repository.dart';

class WatchDeviceLocationUseCase {
  WatchDeviceLocationUseCase(this._repository);

  final DeviceLocationRepository _repository;

  Stream<DeviceLocation> execute() {
    log('Starting device location stream.', name: 'WatchDeviceLocationUseCase');
    return _repository.watchLocation();
  }
}
