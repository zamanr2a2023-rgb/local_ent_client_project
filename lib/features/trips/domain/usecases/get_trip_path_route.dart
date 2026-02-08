import 'dart:developer' as developer;
import 'dart:math' as math;

import '../entities/trip_path_point.dart';
import '../entities/trip_route_estimate.dart';
import '../entities/trip_route_point.dart';
import '../repositories/trip_path_repository.dart';

class GetTripPathRoute {
  GetTripPathRoute(this._repository);

  final TripPathRepository _repository;

  Future<TripRouteEstimate?> call(String tripId) async {
    final points = await _repository.fetchTripPathPoints(tripId);
    if (points.length < 2) {
      return null;
    }
    final distanceKm = _calculateDistance(points);
    if (distanceKm <= 0) {
      developer.log(
        'Percurso sem distância útil para a viagem $tripId. A ignorar.',
        name: 'GetTripPathRoute',
      );
      return null;
    }
    final durationMinutes = _calculateDurationMinutes(points);
    return TripRouteEstimate(
      distanceKm: distanceKm,
      durationMinutes: durationMinutes,
      polylinePoints: points
          .map(
            (point) => TripRoutePoint(
              latitude: point.latitude,
              longitude: point.longitude,
            ),
          )
          .toList(),
      isFallback: false,
    );
  }

  double _calculateDistance(List<TripPathPoint> points) {
    double total = 0;
    for (var i = 1; i < points.length; i += 1) {
      total += _haversineKm(points[i - 1], points[i]);
    }
    return total;
  }

  int _calculateDurationMinutes(List<TripPathPoint> points) {
    final duration = points.last.timestamp.difference(points.first.timestamp);
    return duration.inMinutes < 0 ? 0 : duration.inMinutes;
  }

  double _haversineKm(TripPathPoint from, TripPathPoint to) {
    const radiusKm = 6371;
    final latDelta = _toRadians(to.latitude - from.latitude);
    final lngDelta = _toRadians(to.longitude - from.longitude);
    final lat1 = _toRadians(from.latitude);
    final lat2 = _toRadians(to.latitude);
    final a =
        math.pow(math.sin(latDelta / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(lngDelta / 2), 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return radiusKm * c;
  }

  double _toRadians(double value) => value * (math.pi / 180);
}
