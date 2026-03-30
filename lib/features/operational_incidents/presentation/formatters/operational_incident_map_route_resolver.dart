import 'dart:developer' as developer;
import 'dart:math' as math;

import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../domain/entities/operational_location_sample.dart';

class OperationalIncidentMapRouteResolver {
  const OperationalIncidentMapRouteResolver();

  static const double _earthRadiusMeters = 6371000;
  static const double _maxReferenceDistanceMeters = 100000;

  List<LatLng> resolveExpectedRoute({
    required String? encodedPolyline,
    required OperationalLocationSample origin,
    required OperationalLocationSample latest,
  }) {
    final normalizedPolyline = encodedPolyline?.trim() ?? '';
    if (normalizedPolyline.isEmpty) {
      return const <LatLng>[];
    }

    final decodedPoints = _decodePolyline(normalizedPolyline);
    if (decodedPoints.isEmpty) {
      return const <LatLng>[];
    }

    final referencePoints = <LatLng>[
      LatLng(origin.latitude, origin.longitude),
      LatLng(latest.latitude, latest.longitude),
    ];
    final nearestReferenceDistance = decodedPoints
        .map((point) => _minimumDistanceMeters(point, referencePoints))
        .reduce(math.min);

    if (nearestReferenceDistance <= _maxReferenceDistanceMeters) {
      return decodedPoints;
    }

    developer.log(
      'CRITICAL: Polyline esperada ignorada por estar fora da área do incidente. '
      'encodedPolyline=$normalizedPolyline '
      'nearestReferenceDistanceMeters=${nearestReferenceDistance.toStringAsFixed(0)} '
      'origin=(${origin.latitude}, ${origin.longitude}) '
      'latest=(${latest.latitude}, ${latest.longitude}) '
      'decodedPoints=${decodedPoints.length}',
      name: 'OperationalIncidentMapRouteResolver',
    );
    return const <LatLng>[];
  }

  List<LatLng> _decodePolyline(String encoded) {
    final points = <LatLng>[];
    var index = 0;
    var latitude = 0;
    var longitude = 0;

    try {
      while (index < encoded.length) {
        final latitudeResult = _decodePolylineValue(encoded, index);
        latitude += latitudeResult.value;
        index = latitudeResult.nextIndex;

        final longitudeResult = _decodePolylineValue(encoded, index);
        longitude += longitudeResult.value;
        index = longitudeResult.nextIndex;

        points.add(LatLng(latitude / 1e5, longitude / 1e5));
      }
    } catch (error, stackTrace) {
      developer.log(
        'CRITICAL: Falha ao descodificar polyline esperada do incidente.',
        name: 'OperationalIncidentMapRouteResolver',
        error: error,
        stackTrace: stackTrace,
      );
      return const <LatLng>[];
    }

    return points;
  }

  _DecodedValue _decodePolylineValue(String encoded, int startIndex) {
    var result = 0;
    var shift = 0;
    var index = startIndex;
    var value = 0;
    do {
      value = encoded.codeUnitAt(index) - 63;
      result |= (value & 0x1f) << shift;
      shift += 5;
      index += 1;
    } while (value >= 0x20 && index < encoded.length);
    final decoded = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
    return _DecodedValue(value: decoded, nextIndex: index);
  }

  double _minimumDistanceMeters(LatLng target, List<LatLng> references) {
    return references
        .map((reference) => _distanceMeters(target, reference))
        .reduce(math.min);
  }

  double _distanceMeters(LatLng start, LatLng end) {
    final latitudeDelta = _toRadians(end.latitude - start.latitude);
    final longitudeDelta = _toRadians(end.longitude - start.longitude);
    final startLatitude = _toRadians(start.latitude);
    final endLatitude = _toRadians(end.latitude);

    final haversine =
        math.pow(math.sin(latitudeDelta / 2), 2) +
        math.cos(startLatitude) *
            math.cos(endLatitude) *
            math.pow(math.sin(longitudeDelta / 2), 2);
    final angularDistance = 2 *
        math.atan2(math.sqrt(haversine as num), math.sqrt(1 - haversine));
    return _earthRadiusMeters * angularDistance;
  }

  double _toRadians(double degrees) => degrees * (math.pi / 180);
}

class _DecodedValue {
  const _DecodedValue({required this.value, required this.nextIndex});

  final int value;
  final int nextIndex;
}
