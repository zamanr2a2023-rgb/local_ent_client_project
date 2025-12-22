import '../../domain/entities/driver_location.dart';
import '../../domain/repositories/map_repository.dart';
import '../data_sources/driver_location_data_source.dart';

class MapRepositoryImpl implements MapRepository {
  MapRepositoryImpl(this._dataSource);

  final DriverLocationDataSource _dataSource;

  @override
  Future<List<DriverLocation>> fetchAvailableDrivers() {
    return _dataSource.fetchAvailableDrivers();
  }
}
