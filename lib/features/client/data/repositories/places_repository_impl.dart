import 'dart:developer' as developer;

import '../../domain/entities/place_suggestions_request.dart';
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
  Future<List<PlaceSuggestion>> getSuggestions(
    PlaceSuggestionsRequest request,
  ) async {
    if (request.query.trim().isEmpty) {
      return <PlaceSuggestion>[];
    }
    final countryCodesLabel = request.countryCodes
        .map((code) => code.toUpperCase())
        .join(', ');
    developer.log(
      'A procurar sugestões para "${request.query}" em '
      '$countryCodesLabel'
      '${request.locationBias == null ? '' : ' com bias local'}.',
      name: 'PlacesRepository',
    );
    final payload = await _apiClient.fetchAutocomplete(
      request.query,
      countryCodes: request.countryCodes,
      sessionToken: request.sessionToken,
      latitude: request.locationBias?.latitude,
      longitude: request.locationBias?.longitude,
      radiusMeters: request.locationBias == null ? null : 50000,
    );
    final predictions = payload['predictions'] as List<dynamic>? ?? [];
    return predictions
        .map(
          (dynamic item) => _suggestionMapper.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  @override
  Future<PlaceDetails> getPlaceDetails(
    String placeId, {
    String? sessionToken,
  }) async {
    developer.log(
      'A obter detalhes para $placeId.',
      name: 'PlacesRepository',
    );
    final payload = await _apiClient.fetchPlaceDetails(
      placeId,
      sessionToken: sessionToken,
    );
    final result = payload['result'] as Map<String, dynamic>;
    return _detailsMapper.fromJson(result);
  }

  @override
  Future<PlaceDetails> getPlaceDetailsFromCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    developer.log(
      'A obter morada para coordenadas ($latitude, $longitude).',
      name: 'PlacesRepository',
    );
    final payload = await _apiClient.fetchReverseGeocode(
      latitude: latitude,
      longitude: longitude,
    );
    final results = payload['results'] as List<dynamic>;
    if (results.isEmpty) {
      developer.log(
        'Sem resultados de geocodificação.',
        name: 'PlacesRepository',
      );
      throw Exception('Sem resultados para a localização atual.');
    }
    return _detailsMapper.fromJson(
      results.first as Map<String, dynamic>,
    );
  }
}
