import '../entities/trip_location.dart';
import '../entities/trip.dart';

abstract class TripAssignmentRepository {
  Future<bool> hasAvailableDrivers();

  Future<bool> isReservationAssignmentAvailable({
    required String driverId,
    required DateTime scheduledAt,
    required TripLocation pickup,
    required TripLocation destination,
    String? excludeReservationId,
  });

  Future<String?> reassignTrip({
    required Trip trip,
    required String declinedDriverId,
    required int maxAttempts,
  });
}
