import '../entities/fare_estimate.dart';
import '../entities/lat_lng.dart';
import '../entities/trip.dart';

abstract class TripsRepository {
  Future<FareEstimate> estimateFare({
    required LatLngEntity pickup,
    required LatLngEntity destination,
    required String driverId,
  });

  Future<Trip> requestTrip({
    required String clientId,
    required String driverId,
    required LatLngEntity pickup,
    required LatLngEntity destination,
    required FareEstimate fareEstimate,
  });

  Stream<Trip> watchTrip(String tripId);

  Stream<Trip?> watchDriverTrip(String driverId);

  Stream<List<Trip>> watchDriverRequests(String driverId);

  Future<void> updateTripStatus(String tripId, TripStatus status);

  Future<List<LatLngEntity>> fetchRoutePolyline({
    required LatLngEntity pickup,
    required LatLngEntity destination,
  });
}
