import '../entities/trip.dart';
import '../entities/trip_state.dart';

abstract class TripRepository {
  Future<Trip?> fetchTrip(String tripId);

  Future<void> createTrip(Trip trip);

  Stream<Trip?> watchAssignedTripForDriver(String driverId);

  Stream<Trip?> watchActiveTripForDriver(String driverId);

  Future<void> updateTripStatus({
    required String tripId,
    required TripState state,
    String? reason,
    String? assignedDriverId,
    int? assignmentAttempt,
  });
}
