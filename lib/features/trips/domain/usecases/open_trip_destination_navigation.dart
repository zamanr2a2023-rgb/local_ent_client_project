import '../entities/trip.dart';
import '../entities/trip_route_point.dart';
import '../repositories/trip_navigation_repository.dart';

class OpenTripDestinationNavigation {
  const OpenTripDestinationNavigation(this._repository);

  final TripNavigationRepository _repository;

  Future<bool> call({required Trip trip}) {
    return _repository.openExternalNavigation(
      destination: TripRoutePoint(
        latitude: trip.destination.latitude,
        longitude: trip.destination.longitude,
      ),
      label: trip.destination.address,
    );
  }
}
