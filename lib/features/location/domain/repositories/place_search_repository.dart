import '../entities/place_search_result.dart';

abstract class PlaceSearchRepository {
  Future<List<PlaceSearchResult>> searchPlaces({
    required String query,
    required String locale,
  });
}
