import 'dart:convert';
import 'dart:developer';

import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/config/env.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/http_client.dart';
import '../../domain/entities/lat_lng.dart';

class GoogleRoutingDataSource {
  GoogleRoutingDataSource({
    required HttpClient httpClient,
    String? apiKey,
  })  : _httpClient = httpClient,
        _apiKey = apiKey ?? Env.googleMapsApiKey;

  final HttpClient _httpClient;
  final String _apiKey;

  Future<(double distanceKm, double durationMinutes)> fetchDistanceAndDuration(
    LatLngEntity pickupLatLng,
    LatLngEntity destinationLatLng,
  ) async {
    _ensureApiKey();
    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/distancematrix/json',
      {
        'origins': _formatLatLng(pickupLatLng),
        'destinations': _formatLatLng(destinationLatLng),
        'key': _apiKey,
      },
    );
    log('Requesting distance matrix: $uri', name: 'GoogleRoutingDataSource');

    final response = await _performGet(uri, 'DistanceMatrix');
    final payload = _decodeJson(response);
    final status = payload['status']?.toString();
    if (status != 'OK') {
      throw Failure(
        'Distance matrix request failed.',
        code: status ?? 'UNKNOWN_STATUS',
      );
    }

    final rows = payload['rows'];
    if (rows is! List || rows.isEmpty) {
      throw Failure('Distance matrix response missing rows.');
    }
    final elements = rows.first is Map<String, dynamic>
        ? (rows.first as Map<String, dynamic>)['elements']
        : null;
    if (elements is! List || elements.isEmpty) {
      throw Failure('Distance matrix response missing elements.');
    }
    final element =
        elements.first is Map<String, dynamic> ? elements.first : null;
    if (element is! Map<String, dynamic>) {
      throw Failure('Distance matrix element malformed.');
    }
    final elementStatus = element['status']?.toString();
    if (elementStatus != 'OK') {
      throw Failure(
        'Distance matrix element failed.',
        code: elementStatus ?? 'UNKNOWN_ELEMENT_STATUS',
      );
    }

    final distanceMeters = _extractNumericValue(
      element,
      'distance',
      'value',
    );
    final durationSeconds = _extractNumericValue(
      element,
      'duration',
      'value',
    );

    final distanceKm = distanceMeters / 1000.0;
    final durationMinutes = durationSeconds / 60.0;
    log(
      'Distance matrix result: ${distanceKm.toStringAsFixed(2)}km, '
      '${durationMinutes.toStringAsFixed(1)}min.',
      name: 'GoogleRoutingDataSource',
    );
    return (distanceKm, durationMinutes);
  }

  Future<List<LatLng>> fetchRoutePolyline(
    LatLngEntity pickupLatLng,
    LatLngEntity destinationLatLng,
  ) async {
    _ensureApiKey();
    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/directions/json',
      {
        'origin': _formatLatLng(pickupLatLng),
        'destination': _formatLatLng(destinationLatLng),
        'key': _apiKey,
      },
    );
    log('Requesting directions: $uri', name: 'GoogleRoutingDataSource');

    final response = await _performGet(uri, 'Directions');
    final payload = _decodeJson(response);
    final status = payload['status']?.toString();
    if (status != 'OK') {
      throw Failure(
        'Directions request failed.',
        code: status ?? 'UNKNOWN_STATUS',
      );
    }
    final routes = payload['routes'];
    if (routes is! List || routes.isEmpty) {
      throw Failure('Directions response missing routes.');
    }
    final route = routes.first;
    if (route is! Map<String, dynamic>) {
      throw Failure('Directions route malformed.');
    }
    final polyline = route['overview_polyline'];
    if (polyline is! Map<String, dynamic>) {
      throw Failure('Directions polyline missing.');
    }
    final points = polyline['points']?.toString();
    if (points == null || points.isEmpty) {
      throw Failure('Directions polyline empty.');
    }
    final decoded = _decodePolyline(points);
    log(
      'Decoded ${decoded.length} polyline points.',
      name: 'GoogleRoutingDataSource',
    );
    return decoded;
  }

  Future<String> _performGet(Uri uri, String label) async {
    try {
      final response = await _httpClient.get(uri);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        log(
          '$label request failed: ${response.statusCode} ${response.body}',
          name: 'GoogleRoutingDataSource',
        );
        throw Failure(
          '$label request failed.',
          code: response.statusCode.toString(),
        );
      }
      return response.body;
    } on Failure {
      rethrow;
    } catch (error) {
      log(
        '$label request error: $error',
        name: 'GoogleRoutingDataSource',
      );
      throw Failure(
        '$label request error.',
        code: error.runtimeType.toString(),
      );
    }
  }

  Map<String, dynamic> _decodeJson(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      throw Failure('Unexpected JSON response.');
    } on Failure {
      rethrow;
    } catch (error) {
      log('JSON decode failed: $error', name: 'GoogleRoutingDataSource');
      throw Failure('Failed to decode JSON response.');
    }
  }

  double _extractNumericValue(
    Map<String, dynamic> element,
    String parentKey,
    String valueKey,
  ) {
    final parent = element[parentKey];
    if (parent is! Map<String, dynamic>) {
      throw Failure('Missing $parentKey information.');
    }
    final value = parent[valueKey];
    if (value is num) {
      return value.toDouble();
    }
    throw Failure('Invalid $parentKey value.');
  }

  void _ensureApiKey() {
    if (_apiKey.isEmpty) {
      throw Failure('Google Maps API key is missing.');
    }
  }

  String _formatLatLng(LatLngEntity latLng) {
    return '${latLng.latitude},${latLng.longitude}';
  }

  List<LatLng> _decodePolyline(String encoded) {
    var index = 0;
    var lat = 0;
    var lng = 0;
    final coordinates = <LatLng>[];

    while (index < encoded.length) {
      final latChange = _decodePolylineValue(encoded, index);
      index = latChange.nextIndex;
      lat += latChange.value;

      final lngChange = _decodePolylineValue(encoded, index);
      index = lngChange.nextIndex;
      lng += lngChange.value;

      coordinates.add(
        LatLng(
          lat / 1e5,
          lng / 1e5,
        ),
      );
    }
    return coordinates;
  }

  _PolylineDecodeResult _decodePolylineValue(String encoded, int startIndex) {
    var index = startIndex;
    var result = 0;
    var shift = 0;
    int byte;

    do {
      byte = encoded.codeUnitAt(index++) - 63;
      result |= (byte & 0x1f) << shift;
      shift += 5;
    } while (byte >= 0x20 && index < encoded.length);

    final value = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
    return _PolylineDecodeResult(value, index);
  }
}

class _PolylineDecodeResult {
  const _PolylineDecodeResult(this.value, this.nextIndex);

  final int value;
  final int nextIndex;
}
