import 'dart:convert';
import 'dart:developer' as developer;

import 'package:http/http.dart' as http;

import '../../localization/app_locale_runtime.dart';

class GooglePlacesApiClient {
  GooglePlacesApiClient(this._client, this._apiKey);

  final http.Client _client;
  final String _apiKey;

  Future<Map<String, dynamic>> fetchAutocomplete(
    String query, {
    String? language,
  }) async {
    final effectiveLanguage = language ?? AppLocaleRuntime.apiLanguageTag;
    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/place/autocomplete/json',
      <String, String>{
        'input': query,
        'key': _apiKey,
        'language': effectiveLanguage,
      },
    );
    developer.log(
      'A obter sugestões de destino.',
      name: 'GooglePlacesApiClient',
    );
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      developer.log(
        'Erro HTTP ${response.statusCode} ao obter sugestões.',
        name: 'GooglePlacesApiClient',
      );
      throw Exception('Erro ao obter sugestões de destinos.');
    }
    final Map<String, dynamic> payload =
        json.decode(response.body) as Map<String, dynamic>;
    if (payload['status'] != 'OK' && payload['status'] != 'ZERO_RESULTS') {
      developer.log(
        'Resposta inválida do Google Places: ${payload['status']}.',
        name: 'GooglePlacesApiClient',
      );
      throw Exception('Erro no serviço de destinos.');
    }
    return payload;
  }

  Future<Map<String, dynamic>> fetchPlaceDetails(
    String placeId, {
    String? language,
  }) async {
    final effectiveLanguage = language ?? AppLocaleRuntime.apiLanguageTag;
    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/place/details/json',
      <String, String>{
        'place_id': placeId,
        'fields': 'geometry,formatted_address',
        'key': _apiKey,
        'language': effectiveLanguage,
      },
    );
    developer.log(
      'A obter detalhes do destino.',
      name: 'GooglePlacesApiClient',
    );
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      developer.log(
        'Erro HTTP ${response.statusCode} ao obter detalhes.',
        name: 'GooglePlacesApiClient',
      );
      throw Exception('Erro ao obter detalhes do destino.');
    }
    final Map<String, dynamic> payload =
        json.decode(response.body) as Map<String, dynamic>;
    if (payload['status'] != 'OK') {
      developer.log(
        'Resposta inválida do Google Places: ${payload['status']}.',
        name: 'GooglePlacesApiClient',
      );
      throw Exception('Erro no serviço de destinos.');
    }
    return payload;
  }

  Future<Map<String, dynamic>> fetchReverseGeocode({
    required double latitude,
    required double longitude,
    String? language,
  }) async {
    final effectiveLanguage = language ?? AppLocaleRuntime.apiLanguageTag;
    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/geocode/json',
      <String, String>{
        'latlng': '$latitude,$longitude',
        'key': _apiKey,
        'language': effectiveLanguage,
      },
    );
    developer.log(
      'A obter morada por coordenadas.',
      name: 'GooglePlacesApiClient',
    );
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      developer.log(
        'Erro HTTP ${response.statusCode} ao obter geocódigo.',
        name: 'GooglePlacesApiClient',
      );
      throw Exception('Erro ao obter localização.');
    }
    final Map<String, dynamic> payload =
        json.decode(response.body) as Map<String, dynamic>;
    if (payload['status'] != 'OK') {
      developer.log(
        'Resposta inválida do Google Geocoding: ${payload['status']}.',
        name: 'GooglePlacesApiClient',
      );
      throw Exception('Erro no serviço de localização.');
    }
    return payload;
  }
}
