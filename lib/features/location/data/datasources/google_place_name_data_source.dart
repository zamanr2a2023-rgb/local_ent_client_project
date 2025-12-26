import 'dart:convert';
import 'dart:developer';

import '../../../../core/network/http_client.dart';

class GooglePlaceNameDataSource {
  GooglePlaceNameDataSource({
    required HttpClient httpClient,
    required String apiKey,
  })  : _httpClient = httpClient,
        _apiKey = apiKey;

  final HttpClient _httpClient;
  final String _apiKey;

  Future<String?> fetchPlaceName({
    required double latitude,
    required double longitude,
    required String locale,
  }) async {
    if (_apiKey.isEmpty) {
      log('Google Maps API key is missing.', name: 'GooglePlaceNameDataSource');
      return null;
    }

    final uri = Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
      'latlng': '$latitude,$longitude',
      'language': locale,
      'result_type': 'street_address|premise|point_of_interest',
      'key': _apiKey,
    });

    try {
      final response = await _httpClient.get(uri);
      if (response.statusCode != 200) {
        log(
          'Failed to fetch place name. status=${response.statusCode}',
          name: 'GooglePlaceNameDataSource',
        );
        return null;
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final results = body['results'] as List<dynamic>?;
      if (results == null || results.isEmpty) {
        log('No place results found.', name: 'GooglePlaceNameDataSource');
        return null;
      }

      final first = results.first as Map<String, dynamic>;
      final formattedAddress = first['formatted_address'] as String?;
      return formattedAddress;
    } catch (error, stackTrace) {
      log(
        'Failed to resolve place name.',
        name: 'GooglePlaceNameDataSource',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }
}
