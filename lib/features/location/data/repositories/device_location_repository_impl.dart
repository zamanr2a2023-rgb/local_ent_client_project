import '../../domain/entities/device_location.dart';
import '../../domain/repositories/device_location_repository.dart';
import '../datasources/device_location_data_source.dart';

class DeviceLocationRepositoryImpl implements DeviceLocationRepository {
  DeviceLocationRepositoryImpl(this._dataSource);

  final DeviceLocationDataSource _dataSource;

  @override
  Future<DeviceLocation> getCurrentLocation() {
    return _dataSource.getCurrentLocation();
  }

  @override
  Stream<DeviceLocation> watchLocation() {
    return _dataSource.watchLocation();
  }
}
