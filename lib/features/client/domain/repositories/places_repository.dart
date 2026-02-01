import '../entities/place_details.dart';
import '../entities/place_suggestion.dart';

abstract class PlacesRepository {
  Future<List<PlaceSuggestion>> getSuggestions(String query);
  Future<PlaceDetails> getPlaceDetails(String placeId);
  Future<PlaceDetails> getPlaceDetailsFromCoordinates({
    required double latitude,
    required double longitude,
  });
}
