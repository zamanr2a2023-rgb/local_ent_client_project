import 'trip_route_point.dart';
import 'trip_route_segment_type.dart';

class TripRouteSegment {
  const TripRouteSegment({
    required this.origin,
    required this.destination,
    required this.type,
  });

  final TripRoutePoint origin;
  final TripRoutePoint destination;
  final TripRouteSegmentType type;
}
