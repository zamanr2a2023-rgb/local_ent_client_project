import 'dart:developer';

import '../entities/place_search_response.dart';
import '../repositories/place_search_repository.dart';

class SearchPlacesUseCase {
  SearchPlacesUseCase(this._repository);

  final PlaceSearchRepository _repository;

  Future<PlaceSearchResponse> execute({
    required String query,
    required String locale,
  }) {
    log(
      'Searching places for query="$query" locale=$locale.',
      name: 'SearchPlacesUseCase',
    );
    return _repository.searchPlaces(query: query, locale: locale);
  }
}
