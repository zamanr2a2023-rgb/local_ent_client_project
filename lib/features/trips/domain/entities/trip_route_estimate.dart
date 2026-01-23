import 'trip_route_point.dart';

class TripRouteEstimate {
  final double distanceKm;
  final int durationMinutes;
  final List<TripRoutePoint> polylinePoints;
  final bool isFallback;

  const TripRouteEstimate({
    required this.distanceKm,
    required this.durationMinutes,
    required this.polylinePoints,
    required this.isFallback,
  });
}
