import '../../domain/repositories/place_name_repository.dart';
import '../datasources/google_place_name_data_source.dart';

class PlaceNameRepositoryImpl implements PlaceNameRepository {
  PlaceNameRepositoryImpl(this._dataSource);

  final GooglePlaceNameDataSource _dataSource;

  @override
  Future<String?> resolvePlaceName({
    required double latitude,
    required double longitude,
    required String locale,
  }) {
    return _dataSource.fetchPlaceName(
      latitude: latitude,
      longitude: longitude,
      locale: locale,
    );
  }
}
