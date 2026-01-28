import '../entities/trip.dart';

abstract class TripAssignmentRepository {
  Future<bool> hasAvailableDrivers();

  Future<String?> reassignTrip({
    required Trip trip,
    required String declinedDriverId,
    required int maxAttempts,
  });
}
