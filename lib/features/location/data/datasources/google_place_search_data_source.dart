import 'dart:convert';
import 'dart:developer';

import '../../domain/entities/place_search_result.dart';
import '../../../../core/network/http_client.dart';

class GooglePlaceSearchDataSource {
  GooglePlaceSearchDataSource({
    required HttpClient httpClient,
    required String apiKey,
  })  : _httpClient = httpClient,
        _apiKey = apiKey;

  final HttpClient _httpClient;
  final String _apiKey;

  Future<List<PlaceSearchResult>> searchPlaces({
    required String query,
    required String locale,
  }) async {
    if (_apiKey.isEmpty) {
      log('Google Maps API key is missing.',
          name: 'GooglePlaceSearchDataSource');
      return [];
    }

    final uri = Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
      'address': query,
      'language': locale,
      'key': _apiKey,
    });

    try {
      final response = await _httpClient.get(uri);
      if (response.statusCode != 200) {
        log(
          'Failed to fetch place matches. status=${response.statusCode}',
          name: 'GooglePlaceSearchDataSource',
        );
        return [];
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final results = body['results'] as List<dynamic>?;
      if (results == null || results.isEmpty) {
        log('No place matches found.', name: 'GooglePlaceSearchDataSource');
        return [];
      }

      return results
          .map((result) => _parseResult(result as Map<String, dynamic>))
          .whereType<PlaceSearchResult>()
          .take(6)
          .toList(growable: false);
    } catch (error, stackTrace) {
      log(
        'Failed to search places.',
        name: 'GooglePlaceSearchDataSource',
        error: error,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  PlaceSearchResult? _parseResult(Map<String, dynamic> result) {
    final placeId = result['place_id'] as String?;
    final formattedAddress = result['formatted_address'] as String?;
    final geometry = result['geometry'] as Map<String, dynamic>?;
    final location = geometry?['location'] as Map<String, dynamic>?;
    final latitude = location?['lat'] as num?;
    final longitude = location?['lng'] as num?;

    if (placeId == null || formattedAddress == null) {
      return null;
    }

    if (latitude == null || longitude == null) {
      return null;
    }

    return PlaceSearchResult(
      id: placeId,
      label: formattedAddress,
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
    );
  }
}
