import 'dart:developer' as developer;
import 'dart:math' as math;

import '../../domain/entities/trip_route_estimate.dart';
import '../../domain/entities/trip_route_point.dart';
import '../../domain/repositories/trip_route_repository.dart';
import '../services/google_directions_route_data_source.dart';

class TripRouteRepositoryImpl implements TripRouteRepository {
  TripRouteRepositoryImpl(this._routeDataSource);

  final GoogleDirectionsRouteDataSource _routeDataSource;

  @override
  Future<TripRouteEstimate> fetchRoute({
    required TripRoutePoint origin,
    required TripRoutePoint destination,
  }) async {
    developer.log(
      'A calcular rota estimada para o pedido de viagem.',
      name: 'TripRouteRepositoryImpl',
    );
    try {
      final route = await _routeDataSource.fetchRoute(
        origin: origin,
        destination: destination,
      );
      developer.log(
        'Rota obtida via Directions API.',
        name: 'TripRouteRepositoryImpl',
      );
      return route;
    } catch (error, stackTrace) {
      developer.log(
        'Falha crítica ao obter rota via Directions API. A usar fallback.',
        name: 'TripRouteRepositoryImpl',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
    }
    return _buildFallbackRoute(origin, destination);
  }

  TripRouteEstimate _buildFallbackRoute(
    TripRoutePoint origin,
    TripRoutePoint destination,
  ) {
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
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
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
