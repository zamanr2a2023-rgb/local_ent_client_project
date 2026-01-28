import 'dart:developer' as developer;
import 'dart:math' as math;

import '../entities/geo_bounds.dart';
import '../entities/trip_route_point.dart';

class CalculatePointsBounds {
  const CalculatePointsBounds();

  GeoBounds call(List<TripRoutePoint> points) {
    if (points.isEmpty) {
      developer.log(
        'Sem pontos para calcular limites.',
        name: 'CalculatePointsBounds',
      );
      throw StateError('Sem pontos para calcular limites.');
    }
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
      'Limites calculados a partir de ${points.length} pontos.',
      name: 'CalculatePointsBounds',
    );
    return GeoBounds(
      minLat: minLat,
      maxLat: maxLat,
      minLng: minLng,
      maxLng: maxLng,
    );
  }
}
