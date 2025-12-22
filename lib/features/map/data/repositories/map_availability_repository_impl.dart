import '../../domain/entities/map_availability.dart';
import '../../domain/repositories/map_availability_repository.dart';
import '../data_sources/map_platform_data_source.dart';

class MapAvailabilityRepositoryImpl implements MapAvailabilityRepository {
  MapAvailabilityRepositoryImpl(this._platformDataSource);

  final MapPlatformDataSource _platformDataSource;

  @override
  Future<MapAvailability> fetchAvailability() {
    return _platformDataSource.fetchAvailability();
  }
}
