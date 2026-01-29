import '../entities/trip.dart';
import '../entities/trip_route_point.dart';
import '../repositories/trip_navigation_repository.dart';

class OpenTripPickupNavigation {
  const OpenTripPickupNavigation(this._repository);

  final TripNavigationRepository _repository;

  Future<bool> call({required Trip trip}) {
    return _repository.openExternalNavigation(
      destination: TripRoutePoint(
        latitude: trip.pickup.latitude,
        longitude: trip.pickup.longitude,
      ),
      label: trip.pickup.address,
    );
  }
}
