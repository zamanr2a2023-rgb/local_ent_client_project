import '../entities/place_suggestion.dart';
import '../repositories/places_repository.dart';

class GetPlaceSuggestions {
  const GetPlaceSuggestions(this._repository);

  final PlacesRepository _repository;

  Future<List<PlaceSuggestion>> call(String query) {
    return _repository.getSuggestions(query);
  }
}
