import 'dart:developer' as developer;

import '../../domain/entities/place_details.dart';
import '../../domain/entities/place_suggestion.dart';
import '../../domain/repositories/places_repository.dart';
import '../mappers/place_details_mapper.dart';
import '../mappers/place_suggestion_mapper.dart';
import '../../../../core/data/network/google_places_api_client.dart';

class PlacesRepositoryImpl implements PlacesRepository {
  PlacesRepositoryImpl(
    this._apiClient,
    this._suggestionMapper,
    this._detailsMapper,
  );

  final GooglePlacesApiClient _apiClient;
  final PlaceSuggestionMapper _suggestionMapper;
  final PlaceDetailsMapper _detailsMapper;

  @override
  Future<List<PlaceSuggestion>> getSuggestions(String query) async {
    if (query.trim().isEmpty) {
      return <PlaceSuggestion>[];
    }
    developer.log(
      'A procurar sugestões para "$query".',
      name: 'PlacesRepository',
    );
    final payload = await _apiClient.fetchAutocomplete(query);
    final predictions = payload['predictions'] as List<dynamic>;
    return predictions
        .map((dynamic item) => _suggestionMapper.fromJson(
              item as Map<String, dynamic>,
            ))
        .toList();
  }

  @override
  Future<PlaceDetails> getPlaceDetails(String placeId) async {
    developer.log(
      'A obter detalhes para $placeId.',
      name: 'PlacesRepository',
    );
    final payload = await _apiClient.fetchPlaceDetails(placeId);
    final result = payload['result'] as Map<String, dynamic>;
    return _detailsMapper.fromJson(result);
  }
}
