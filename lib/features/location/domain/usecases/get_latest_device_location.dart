import 'dart:developer';

import '../entities/device_location.dart';
import '../repositories/device_location_repository.dart';

class GetLatestDeviceLocationUseCase {
  GetLatestDeviceLocationUseCase(this._repository);

  final DeviceLocationRepository _repository;

  Future<DeviceLocation> execute() async {
    log('Fetching latest device location.', name: 'GetLatestDeviceLocationUseCase');
    return _repository.watchLocation().first;
  }
}
