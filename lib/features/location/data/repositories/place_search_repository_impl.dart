import '../../domain/entities/place_search_result.dart';
import '../../domain/repositories/place_search_repository.dart';
import '../datasources/google_place_search_data_source.dart';

class PlaceSearchRepositoryImpl implements PlaceSearchRepository {
  PlaceSearchRepositoryImpl(this._dataSource);

  final GooglePlaceSearchDataSource _dataSource;

  @override
  Future<List<PlaceSearchResult>> searchPlaces({
    required String query,
    required String locale,
  }) {
    return _dataSource.searchPlaces(query: query, locale: locale);
  }
}
