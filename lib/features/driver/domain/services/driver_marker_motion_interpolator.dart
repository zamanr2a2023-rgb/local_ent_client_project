import 'dart:math' as math;

import '../entities/driver_location.dart';

class DriverMarkerMotionInterpolator {
  const DriverMarkerMotionInterpolator({
    this.minAnimationDuration = const Duration(milliseconds: 350),
    this.maxAnimationDuration = const Duration(milliseconds: 2200),
    this.nominalSpeedMetersPerSecond = 12,
    this.maxAnimatedDistanceMeters = double.infinity,
  });

  final Duration minAnimationDuration;
  final Duration maxAnimationDuration;
  final double nominalSpeedMetersPerSecond;
  final double maxAnimatedDistanceMeters;

  bool shouldAnimate({
    required DriverLocation from,
    required DriverLocation to,
  }) {
    final travelDistanceMeters = distanceMeters(
      startLatitude: from.latitude,
      startLongitude: from.longitude,
      endLatitude: to.latitude,
      endLongitude: to.longitude,
    );
    return travelDistanceMeters >= 1 &&
        travelDistanceMeters <= maxAnimatedDistanceMeters;
  }

  Duration recommendDuration({
    required DriverLocation from,
    required DriverLocation to,
  }) {
    final distance = distanceMeters(
      startLatitude: from.latitude,
      startLongitude: from.longitude,
      endLatitude: to.latitude,
      endLongitude: to.longitude,
    );
    final rawMilliseconds = (distance / nominalSpeedMetersPerSecond * 1000)
        .round();
    final clampedMilliseconds = rawMilliseconds.clamp(
      minAnimationDuration.inMilliseconds,
      maxAnimationDuration.inMilliseconds,
    );
    return Duration(milliseconds: clampedMilliseconds);
  }

  DriverLocation interpolate({
    required DriverLocation from,
    required DriverLocation to,
    required double progress,
  }) {
    final normalizedProgress = progress.clamp(0.0, 1.0);
    return DriverLocation(
      latitude: _lerp(from.latitude, to.latitude, normalizedProgress),
      longitude: _lerp(from.longitude, to.longitude, normalizedProgress),
      updatedAt: to.updatedAt,
      lastUpdatedAt: to.lastUpdatedAt,
      heading: _interpolateHeading(
        from.heading,
        to.heading,
        normalizedProgress,
      ),
      speed: _interpolateNullableDouble(
        from.speed,
        to.speed,
        normalizedProgress,
      ),
    );
  }

  double distanceMeters({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) {
    const earthRadiusMeters = 6371000.0;
    final startLat = _toRadians(startLatitude);
    final endLat = _toRadians(endLatitude);
    final deltaLat = _toRadians(endLatitude - startLatitude);
    final deltaLng = _toRadians(endLongitude - startLongitude);
    final haversine =
        math.pow(math.sin(deltaLat / 2), 2) +
        math.cos(startLat) *
            math.cos(endLat) *
            math.pow(math.sin(deltaLng / 2), 2);
    final angularDistance =
        2 * math.atan2(math.sqrt(haversine), math.sqrt(1 - haversine));
    return earthRadiusMeters * angularDistance;
  }

  double _lerp(double from, double to, double progress) {
    return from + (to - from) * progress;
  }

  double? _interpolateNullableDouble(
    double? from,
    double? to,
    double progress,
  ) {
    if (from == null && to == null) {
      return null;
    }
    if (from == null) {
      return to;
    }
    if (to == null) {
      return from;
    }
    return _lerp(from, to, progress);
  }

  double? _interpolateHeading(
    double? from,
    double? to,
    double progress,
  ) {
    if (from == null && to == null) {
      return null;
    }
    if (from == null) {
      return to;
    }
    if (to == null) {
      return from;
    }
    final delta = ((to - from + 540) % 360) - 180;
    final value = from + (delta * progress);
    return _normalizeDegrees(value);
  }

  double _normalizeDegrees(double value) {
    final normalized = value % 360;
    if (normalized < 0) {
      return normalized + 360;
    }
    return normalized;
  }

  double _toRadians(double degrees) => degrees * math.pi / 180;
}
