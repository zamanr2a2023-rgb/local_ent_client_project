import '../entities/driver_response.dart';
import '../entities/geo_point.dart';
import '../entities/trip.dart';
import '../entities/trip_status.dart';

abstract class TripsRepository {
  Future<Trip> createImmediateTripRequest({
    required String clientId,
    required GeoPoint pickup,
    required GeoPoint destination,
  });

  Future<Trip> fetchTrip({
    required String tripId,
  });

  Future<Trip> assignDriver({
    required String tripId,
  });

  Future<Trip> driverRespond({
    required String tripId,
    required DriverResponse response,
  });

  Future<Trip> updateTripStatus({
    required String tripId,
    required TripStatus nextStatus,
  });

  Future<Trip> requestExtension({
    required String tripId,
  });

  Future<Trip> respondToExtension({
    required String tripId,
    required bool accepted,
  });

  Future<List<Trip>> fetchTrips();

  Stream<Trip> watchTrip({
    required String tripId,
  });

  Stream<List<Trip>> watchDriverInbox({
    required String driverId,
  });

  Future<Trip> cancelTrip({
    required String tripId,
    required TripStatus status,
    int? cancellationFeeCents,
    String? cancellationReason,
    String? cancellationNote,
  });

  Future<Trip> markNoShow({
    required String tripId,
    required int feeCents,
  });
}
