import '../entities/trip_route_estimate.dart';
import '../entities/trip_route_point.dart';

abstract class TripRouteRepository {
  Future<TripRouteEstimate> fetchRoute({
    required TripRoutePoint origin,
    required TripRoutePoint destination,
  });
}
