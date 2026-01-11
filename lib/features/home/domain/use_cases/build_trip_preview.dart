import 'dart:developer';
import 'dart:math' as math;

import '../../../../core/time/clock.dart';
import '../../../billing/domain/repositories/pricing_repository.dart';
import '../../../tariffs/domain/repositories/tariff_repository.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_status.dart';
import '../entities/trip_preview.dart';

class BuildTripPreviewUseCase {
  BuildTripPreviewUseCase({
    required PricingRepository pricingRepository,
    required TariffRepository tariffRepository,
    required Clock clock,
  }) : _pricingRepository = pricingRepository,
       _tariffRepository = tariffRepository,
       _clock = clock;

  final PricingRepository _pricingRepository;
  final TariffRepository _tariffRepository;
  final Clock _clock;

  Future<TripPreviewResult> execute(BuildTripPreviewRequest request) async {
    log(
      'BuildTripPreviewUseCase: building preview route and estimate.',
      name: 'BuildTripPreviewUseCase',
    );

    final route = _buildRoute(
      pickup: request.pickup,
      destination: request.destination,
    );

    final trip = _buildPreviewTrip(
      pickup: request.pickup,
      destination: request.destination,
      route: route,
    );

    final tariffConfig = await _tariffRepository.fetchTariffConfig();
    final fareCents = await _pricingRepository.computeFareCents(
      trip: trip,
      tariffConfig: tariffConfig,
    );

    final estimate = HomeTripEstimate(
      totalPrice: fareCents / 100,
      duration: route.duration,
    );

    log(
      'BuildTripPreviewUseCase: preview ready '
      'distanceMeters=${route.distanceMeters.toStringAsFixed(0)} '
      'durationSeconds=${route.duration.inSeconds} '
      'fareCents=$fareCents.',
      name: 'BuildTripPreviewUseCase',
    );

    return TripPreviewResult(route: route, estimate: estimate);
  }

  HomeTripRoute _buildRoute({
    required GeoPoint pickup,
    required GeoPoint destination,
  }) {
    final distanceMeters = _distanceMeters(pickup, destination);
    final durationSeconds = (distanceMeters / _averageSpeedMetersPerSecond)
        .ceil()
        .clamp(1, 60 * 60)
        .toInt();

    return HomeTripRoute(
      points: _interpolateRoute(pickup, destination),
      distanceMeters: distanceMeters,
      duration: Duration(seconds: durationSeconds),
    );
  }

  Trip _buildPreviewTrip({
    required GeoPoint pickup,
    required GeoPoint destination,
    required HomeTripRoute route,
  }) {
    final now = _clock.now();
    return Trip(
      id: 'preview',
      riderId: 'preview',
      status: TripStatus.requested,
      requestedAt: now,
      updatedAt: now,
      pickup: pickup,
      dropoff: destination,
      tripDistanceMeters: route.distanceMeters.round(),
      tripDurationSeconds: route.duration.inSeconds,
      routePoints: route.points,
    );
  }

  double _distanceMeters(GeoPoint start, GeoPoint end) {
    const earthRadius = 6371000.0;
    final lat1 = _toRadians(start.latitude);
    final lat2 = _toRadians(end.latitude);
    final deltaLat = _toRadians(end.latitude - start.latitude);
    final deltaLon = _toRadians(end.longitude - start.longitude);

    final a = math.pow(math.sin(deltaLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(deltaLon / 2), 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  double _toRadians(double degrees) => degrees * (math.pi / 180.0);

  List<GeoPoint> _interpolateRoute(GeoPoint start, GeoPoint end) {
    const segments = 8;
    return List<GeoPoint>.generate(
      segments,
      (index) {
        final factor = index / (segments - 1);
        return GeoPoint(
          latitude: start.latitude + (end.latitude - start.latitude) * factor,
          longitude:
              start.longitude + (end.longitude - start.longitude) * factor,
        );
      },
      growable: false,
    );
  }
}

class BuildTripPreviewRequest {
  const BuildTripPreviewRequest({
    required this.pickup,
    required this.destination,
  });

  final GeoPoint pickup;
  final GeoPoint destination;
}

class TripPreviewResult {
  const TripPreviewResult({required this.route, required this.estimate});

  final HomeTripRoute route;
  final HomeTripEstimate estimate;
}

const double _averageSpeedMetersPerSecond = 11.0;
