import 'dart:developer' as developer;
import 'dart:math' as math;

import '../../domain/entities/trip_route_estimate.dart';
import '../../domain/entities/trip_route_point.dart';
import '../../domain/repositories/trip_route_repository.dart';

class TripRouteRepositoryImpl implements TripRouteRepository {
  @override
  Future<TripRouteEstimate> fetchRoute({
    required TripRoutePoint origin,
    required TripRoutePoint destination,
  }) async {
    developer.log(
      'A calcular rota estimada para o pedido de viagem.',
      name: 'TripRouteRepositoryImpl',
    );
    final distanceKm = _haversineKm(
      origin.latitude,
      origin.longitude,
      destination.latitude,
      destination.longitude,
    );
    const averageSpeedKmh = 35.0;
    final durationMinutes = distanceKm == 0
        ? 0
        : (distanceKm / averageSpeedKmh * 60).ceil();
    developer.log(
      'Rota estimada com ${distanceKm.toStringAsFixed(2)} km.',
      name: 'TripRouteRepositoryImpl',
    );
    return TripRouteEstimate(
      distanceKm: distanceKm,
      durationMinutes: durationMinutes,
      polylinePoints: <TripRoutePoint>[origin, destination],
      isFallback: true,
    );
  }

  double _haversineKm(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRadians(endLat - startLat);
    final dLng = _toRadians(endLng - startLng);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(startLat)) *
            math.cos(_toRadians(endLat)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  double _toRadians(double degrees) {
    return degrees * (math.pi / 180);
  }
}
