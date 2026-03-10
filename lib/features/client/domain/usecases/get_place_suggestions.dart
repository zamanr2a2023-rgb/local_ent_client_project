import '../entities/place_suggestions_request.dart';
import '../entities/place_suggestion.dart';
import '../repositories/places_repository.dart';

class GetPlaceSuggestions {
  const GetPlaceSuggestions(this._repository);

  final PlacesRepository _repository;

  Future<List<PlaceSuggestion>> call(PlaceSuggestionsRequest request) {
    return _repository.getSuggestions(request);
  }
}
