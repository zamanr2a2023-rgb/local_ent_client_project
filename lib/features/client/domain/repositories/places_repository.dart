import '../entities/place_suggestions_request.dart';
import '../entities/place_details.dart';
import '../entities/place_suggestion.dart';

abstract class PlacesRepository {
  Future<List<PlaceSuggestion>> getSuggestions(PlaceSuggestionsRequest request);
  Future<PlaceDetails> getPlaceDetails(
    String placeId, {
    String? sessionToken,
  });
  Future<PlaceDetails> getPlaceDetailsFromCoordinates({
    required double latitude,
    required double longitude,
  });
}
