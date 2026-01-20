import '../entities/place_search_response.dart';

abstract class PlaceSearchRepository {
  Future<PlaceSearchResponse> searchPlaces({
    required String query,
    required String locale,
  });
}
