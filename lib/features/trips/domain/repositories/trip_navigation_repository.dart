import '../entities/trip_route_point.dart';

abstract class TripNavigationRepository {
  Future<bool> openExternalNavigation({
    required TripRoutePoint destination,
    String? label,
  });
}
