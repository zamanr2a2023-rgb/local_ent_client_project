import 'dart:math' as math;

import '../entities/trip_route_point.dart';

class RouteUpdateDecision {
  const RouteUpdateDecision({
    required this.shouldRequest,
    this.elapsed,
    this.distanceMeters,
  });

  final bool shouldRequest;
  final Duration? elapsed;
  final double? distanceMeters;
}

class ShouldRequestRouteUpdate {
  const ShouldRequestRouteUpdate();

  RouteUpdateDecision call({
    required DateTime now,
    required DateTime? lastRoutedAt,
    required TripRoutePoint? lastOrigin,
    required TripRoutePoint? currentOrigin,
    required Duration minInterval,
    required double minDistanceMeters,
  }) {
    if (lastRoutedAt == null) {
      return const RouteUpdateDecision(shouldRequest: true);
    }
    final elapsed = now.difference(lastRoutedAt);
    if (elapsed >= minInterval) {
      return RouteUpdateDecision(shouldRequest: true, elapsed: elapsed);
    }
    if (lastOrigin == null || currentOrigin == null) {
      return RouteUpdateDecision(shouldRequest: false, elapsed: elapsed);
    }
    final distanceMeters = _haversineMeters(lastOrigin, currentOrigin);
    if (distanceMeters >= minDistanceMeters) {
      return RouteUpdateDecision(
        shouldRequest: true,
        elapsed: elapsed,
        distanceMeters: distanceMeters,
      );
    }
    return RouteUpdateDecision(
      shouldRequest: false,
      elapsed: elapsed,
      distanceMeters: distanceMeters,
    );
  }

  double _haversineMeters(TripRoutePoint from, TripRoutePoint to) {
    const earthRadiusMeters = 6371000.0;
    final fromLat = _toRadians(from.latitude);
    final toLat = _toRadians(to.latitude);
    final deltaLat = _toRadians(to.latitude - from.latitude);
    final deltaLon = _toRadians(to.longitude - from.longitude);
    final a =
        math.sin(deltaLat / 2) * math.sin(deltaLat / 2) +
        math.cos(fromLat) *
            math.cos(toLat) *
            math.sin(deltaLon / 2) *
            math.sin(deltaLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusMeters * c;
  }

  double _toRadians(double value) => value * math.pi / 180;
}
