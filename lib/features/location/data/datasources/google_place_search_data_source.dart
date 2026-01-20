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

    final regionCode = _regionCodeForLocale(locale);
    final bounds = _serviceAreaBoundsForRegion(regionCode);
    final queryParameters = <String, String>{
      'address': query,
      'language': locale,
      'key': _apiKey,
    };
    if (regionCode != null && regionCode.isNotEmpty) {
      queryParameters['region'] = regionCode.toLowerCase();
      queryParameters['components'] = 'country:$regionCode';
    }
    if (bounds != null) {
      queryParameters['bounds'] = bounds;
    }

    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/geocode/json',
      queryParameters,
    );

    log(
      'Searching places with region=${regionCode ?? "none"} '
      'bounds=${bounds ?? "none"}.',
      name: 'GooglePlaceSearchDataSource',
    );

    try {
      final response = await _httpClient.get(uri);
      if (response.statusCode != 200) {
        log(
          'Failed to fetch place matches. status=${response.statusCode}',
          name: 'GooglePlaceSearchDataSource',
        );
        throw const PlaceSearchRemoteException('Non-200 response');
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
      throw PlaceSearchRemoteException(error.toString());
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

    final splitAddress = _splitAddress(formattedAddress);

    return PlaceSearchResult(
      id: placeId,
      label: formattedAddress,
      primaryText: splitAddress.primary,
      secondaryText: splitAddress.secondary,
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
    );
  }

  String? _regionCodeForLocale(String locale) {
    if (locale.isEmpty) {
      return null;
    }
    final separator = locale.contains('-') ? '-' : '_';
    final parts = locale.split(separator);
    if (parts.length < 2) {
      return null;
    }
    return parts[1].toUpperCase();
  }

  String? _serviceAreaBoundsForRegion(String? regionCode) {
    if (regionCode == null) {
      return null;
    }
    switch (regionCode.toUpperCase()) {
      case 'PT':
        return '38.5100,-9.3050|38.9000,-9.0200';
      default:
        return null;
    }
  }

  _AddressParts _splitAddress(String formattedAddress) {
    final parts =
        formattedAddress.split(',').map((part) => part.trim()).toList();
    if (parts.isEmpty) {
      return _AddressParts(primary: formattedAddress, secondary: null);
    }
    final primary = parts.first;
    final secondary = parts.length > 1 ? parts.sublist(1).join(', ') : null;
    return _AddressParts(primary: primary, secondary: secondary);
  }
}

class _AddressParts {
  const _AddressParts({required this.primary, this.secondary});

  final String primary;
  final String? secondary;
}

class PlaceSearchRemoteException implements Exception {
  const PlaceSearchRemoteException(this.message);

  final String message;

  @override
  String toString() => 'PlaceSearchRemoteException($message)';
}
