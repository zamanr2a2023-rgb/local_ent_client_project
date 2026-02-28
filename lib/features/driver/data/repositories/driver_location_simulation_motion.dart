import 'dart:math' as math;

import '../../domain/entities/driver_location.dart';
import 'driver_location_simulation_target.dart';

class DriverLocationSimulationMotion {
  const DriverLocationSimulationMotion();

  static const double _earthRadiusMeters = 6371000;

  double distanceMeters({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) {
    final deltaLatitude = _toRadians(endLatitude - startLatitude);
    final deltaLongitude = _toRadians(endLongitude - startLongitude);
    final a =
        math.pow(math.sin(deltaLatitude / 2), 2) +
        math.cos(_toRadians(startLatitude)) *
            math.cos(_toRadians(endLatitude)) *
            math.pow(math.sin(deltaLongitude / 2), 2);
    final c = 2 * math.asin(math.sqrt(a));
    return _earthRadiusMeters * c;
  }

  double bearingDegrees({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) {
    final startLatRad = _toRadians(startLatitude);
    final endLatRad = _toRadians(endLatitude);
    final deltaLongitudeRad = _toRadians(endLongitude - startLongitude);
    final y = math.sin(deltaLongitudeRad) * math.cos(endLatRad);
    final x =
        math.cos(startLatRad) * math.sin(endLatRad) -
        math.sin(startLatRad) *
            math.cos(endLatRad) *
            math.cos(deltaLongitudeRad);
    final bearing = _toDegrees(math.atan2(y, x));
    return (bearing + 360) % 360;
  }

  DriverLocation moveTowardsTarget({
    required DriverLocation current,
    required DriverLocationSimulationTarget target,
    required DateTime now,
    required Duration elapsed,
    required double speedMetersPerSecond,
    required double arrivalThresholdMeters,
  }) {
    final distanceToTarget = distanceMeters(
      startLatitude: current.latitude,
      startLongitude: current.longitude,
      endLatitude: target.pickupLatitude,
      endLongitude: target.pickupLongitude,
    );
    if (distanceToTarget <= arrivalThresholdMeters) {
      return DriverLocation(
        latitude: target.pickupLatitude,
        longitude: target.pickupLongitude,
        updatedAt: now,
        lastUpdatedAt: now,
        heading: current.heading,
        speed: 0,
      );
    }
    final elapsedSeconds = elapsed.inMilliseconds <= 0
        ? 0
        : elapsed.inMilliseconds / 1000;
    final requestedStepMeters = elapsedSeconds * speedMetersPerSecond;
    final maxStepMeters = math.max(
      0,
      distanceToTarget - arrivalThresholdMeters,
    );
    final stepMeters = math.min(requestedStepMeters, maxStepMeters).toDouble();
    if (stepMeters <= 0) {
      return DriverLocation(
        latitude: current.latitude,
        longitude: current.longitude,
        updatedAt: now,
        lastUpdatedAt: now,
        heading: current.heading,
        speed: 0,
      );
    }
    final heading = bearingDegrees(
      startLatitude: current.latitude,
      startLongitude: current.longitude,
      endLatitude: target.pickupLatitude,
      endLongitude: target.pickupLongitude,
    );
    final nextPoint = _offsetPoint(
      latitude: current.latitude,
      longitude: current.longitude,
      headingDegrees: heading,
      distanceMeters: stepMeters,
    );
    final remainingDistance = distanceMeters(
      startLatitude: nextPoint.latitude,
      startLongitude: nextPoint.longitude,
      endLatitude: target.pickupLatitude,
      endLongitude: target.pickupLongitude,
    );
    final hasArrived = remainingDistance <= arrivalThresholdMeters;
    return DriverLocation(
      latitude: hasArrived ? target.pickupLatitude : nextPoint.latitude,
      longitude: hasArrived ? target.pickupLongitude : nextPoint.longitude,
      updatedAt: now,
      lastUpdatedAt: now,
      heading: heading,
      speed: hasArrived ? 0 : speedMetersPerSecond,
    );
  }

  DriverLocation buildFallbackSeed({
    required DriverLocationSimulationTarget target,
    required DateTime now,
    double minOffsetMeters = 250,
    double maxOffsetMeters = 450,
  }) {
    final hash = target.tripId.hashCode & 0x7fffffff;
    final offsetRangeMeters = math.max(
      1,
      (maxOffsetMeters - minOffsetMeters).round(),
    );
    final radialOffsetMeters =
        minOffsetMeters + (hash % offsetRangeMeters).toDouble();
    final inwardBearing = (hash % 3600) / 10.0;
    final outwardBearing = (inwardBearing + 180) % 360;
    final seedPoint = _offsetPoint(
      latitude: target.pickupLatitude,
      longitude: target.pickupLongitude,
      headingDegrees: outwardBearing,
      distanceMeters: radialOffsetMeters,
    );
    return DriverLocation(
      latitude: seedPoint.latitude,
      longitude: seedPoint.longitude,
      updatedAt: now,
      lastUpdatedAt: now,
      heading: inwardBearing,
      speed: 0,
    );
  }

  _LatLngPoint _offsetPoint({
    required double latitude,
    required double longitude,
    required double headingDegrees,
    required double distanceMeters,
  }) {
    final angularDistance = distanceMeters / _earthRadiusMeters;
    final headingRad = _toRadians(headingDegrees);
    final latitudeRad = _toRadians(latitude);
    final longitudeRad = _toRadians(longitude);
    final nextLatitudeRad = math.asin(
      math.sin(latitudeRad) * math.cos(angularDistance) +
          math.cos(latitudeRad) *
              math.sin(angularDistance) *
              math.cos(headingRad),
    );
    final nextLongitudeRad =
        longitudeRad +
        math.atan2(
          math.sin(headingRad) *
              math.sin(angularDistance) *
              math.cos(latitudeRad),
          math.cos(angularDistance) -
              math.sin(latitudeRad) * math.sin(nextLatitudeRad),
        );
    return _LatLngPoint(
      latitude: _toDegrees(nextLatitudeRad),
      longitude: _normalizeLongitude(_toDegrees(nextLongitudeRad)),
    );
  }

  double _toRadians(double degrees) {
    return degrees * (math.pi / 180);
  }

  double _toDegrees(double radians) {
    return radians * (180 / math.pi);
  }

  double _normalizeLongitude(double longitude) {
    var normalized = longitude;
    while (normalized > 180) {
      normalized -= 360;
    }
    while (normalized < -180) {
      normalized += 360;
    }
    return normalized;
  }
}

class _LatLngPoint {
  const _LatLngPoint({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}
