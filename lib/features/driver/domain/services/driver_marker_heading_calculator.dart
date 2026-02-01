import '../entities/driver_location.dart';

class DriverMarkerHeadingCalculator {
  const DriverMarkerHeadingCalculator({
    this.assetHeadingOffsetDegrees = 0,
  });

  final double assetHeadingOffsetDegrees;

  double toMapRotation(DriverLocation? location) {
    final heading = location?.heading ?? 0;
    return _normalizeDegrees(heading + assetHeadingOffsetDegrees);
  }

  double _normalizeDegrees(double value) {
    final normalized = value % 360;
    if (normalized < 0) {
      return normalized + 360;
    }
    return normalized;
  }
}
