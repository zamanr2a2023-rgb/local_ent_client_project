import 'dart:developer' as developer;
import 'dart:math' as math;

import '../entities/geo_bounds.dart';
import '../entities/trip_route_estimate.dart';

class CalculateRouteBounds {
  const CalculateRouteBounds();

  GeoBounds call(TripRouteEstimate route) {
    final points = route.polylinePoints;
    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;
    for (final point in points.skip(1)) {
      minLat = math.min(minLat, point.latitude);
      maxLat = math.max(maxLat, point.latitude);
      minLng = math.min(minLng, point.longitude);
      maxLng = math.max(maxLng, point.longitude);
    }
    developer.log(
      'Limites da rota calculados (rota: ${route.hashCode}, pontos: ${points.length}).',
      name: 'CalculateRouteBounds',
    );
    return GeoBounds(
      minLat: minLat,
      maxLat: maxLat,
      minLng: minLng,
      maxLng: maxLng,
    );
  }
}
