import '../entities/trip_route_estimate.dart';
import '../entities/trip_route_point.dart';
import '../repositories/trip_route_repository.dart';

class GetTripRoute {
  const GetTripRoute(this.repository);

  final TripRouteRepository repository;

  Future<TripRouteEstimate> call({
    required TripRoutePoint origin,
    required TripRoutePoint destination,
  }) {
    return repository.fetchRoute(
      origin: origin,
      destination: destination,
    );
  }
}
