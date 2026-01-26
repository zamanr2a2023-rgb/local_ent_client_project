import 'trip_route_point.dart';

class TripRouteSegment {
  const TripRouteSegment({
    required this.origin,
    required this.destination,
  });

  final TripRoutePoint origin;
  final TripRoutePoint destination;
}
