import 'dart:convert';
import 'dart:developer' as developer;

import 'package:http/http.dart' as http;

import '../../../app/config/environment_config.dart';
import '../../localization/app_locale_runtime.dart';

class GooglePlacesApiClient {
  GooglePlacesApiClient(this._client, [String? apiKeyOverride])
    : _apiKeyOverride = apiKeyOverride?.trim();

  final http.Client _client;
  final String? _apiKeyOverride;

  String get _apiKey {
    final override = _apiKeyOverride;
    if (override != null && override.isNotEmpty) {
      return override;
    }
    return EnvironmentConfig.googleMapsApiKey.trim();
  }

  Future<Map<String, dynamic>> fetchAutocomplete(
    String query, {
    String? language,
    required List<String> countryCodes,
    required String sessionToken,
    double? latitude,
    double? longitude,
    int? radiusMeters,
  }) async {
    final trimmedApiKey = _apiKey;
    if (trimmedApiKey.isEmpty) {
      developer.log(
        'Chave Google Maps/Places em falta; autocomplete indisponível.',
        name: 'GooglePlacesApiClient',
      );
      throw Exception('Chave da API de destinos em falta.');
    }
    final effectiveLanguage = language ?? AppLocaleRuntime.apiLanguageTag;
    final normalizedCountryCodes = countryCodes
        .map((code) => code.trim().toLowerCase())
        .where((code) => code.isNotEmpty)
        .toList(growable: false);
    if (normalizedCountryCodes.isEmpty) {
      throw ArgumentError.value(
        countryCodes,
        'countryCodes',
        'At least one country code is required.',
      );
    }
    final components = normalizedCountryCodes
        .map((code) => 'country:$code')
        .join('|');
    final hasBiasCoordinates =
        latitude != null && longitude != null && radiusMeters != null;
    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/place/autocomplete/json',
      <String, String>{
        'input': query,
        'key': trimmedApiKey,
        'language': effectiveLanguage,
        'components': components,
        'sessiontoken': sessionToken,
        'types': 'geocode',
        if (latitude != null && longitude != null)
          'location': '$latitude,$longitude',
        if (latitude != null && longitude != null && radiusMeters != null)
          'radius': radiusMeters.toString(),
      },
    );
    developer.log(
      'A obter sugestões de destino com restrição por país '
      '${normalizedCountryCodes.map((code) => code.toUpperCase()).join(', ')} '
      '(components=$components)'
      '${hasBiasCoordinates ? ' com coordenadas de bias' : ' sem coordenadas de bias'}.',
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
      final errorMessage = payload['error_message'] as String?;
      developer.log(
        'Resposta inválida do Google Places: ${payload['status']}'
        '${errorMessage == null ? '' : ' ($errorMessage)'}.',
        name: 'GooglePlacesApiClient',
      );
      throw Exception('Erro no serviço de destinos.');
    }
    return payload;
  }

  Future<Map<String, dynamic>> fetchPlaceDetails(
    String placeId, {
    String? language,
    String? sessionToken,
  }) async {
    final trimmedApiKey = _apiKey;
    if (trimmedApiKey.isEmpty) {
      developer.log(
        'Chave Google Maps/Places em falta para detalhes.',
        name: 'GooglePlacesApiClient',
      );
      throw Exception('Chave da API de destinos em falta.');
    }
    final effectiveLanguage = language ?? AppLocaleRuntime.apiLanguageTag;
    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/place/details/json',
      <String, String>{
        'place_id': placeId,
        'fields': 'geometry,formatted_address',
        'key': trimmedApiKey,
        'language': effectiveLanguage,
        if (sessionToken != null && sessionToken.trim().isNotEmpty)
          'sessiontoken': sessionToken,
      },
    );
    developer.log(
      'A obter detalhes do destino${sessionToken == null ? '' : ' com session token'}.',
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
      final errorMessage = payload['error_message'] as String?;
      developer.log(
        'Resposta inválida do Google Places: ${payload['status']}'
        '${errorMessage == null ? '' : ' ($errorMessage)'}.',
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
    final trimmedApiKey = _apiKey;
    if (trimmedApiKey.isEmpty) {
      developer.log(
        'Chave Google Maps/Places em falta para geocodificação.',
        name: 'GooglePlacesApiClient',
      );
      throw Exception('Chave da API de localização em falta.');
    }
    final effectiveLanguage = language ?? AppLocaleRuntime.apiLanguageTag;
    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/geocode/json',
      <String, String>{
        'latlng': '$latitude,$longitude',
        'key': trimmedApiKey,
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
      final errorMessage = payload['error_message'] as String?;
      developer.log(
        'Resposta inválida do Google Geocoding: ${payload['status']}'
        '${errorMessage == null ? '' : ' ($errorMessage)'}.',
        name: 'GooglePlacesApiClient',
      );
      throw Exception('Erro no serviço de localização.');
    }
    return payload;
  }
}
