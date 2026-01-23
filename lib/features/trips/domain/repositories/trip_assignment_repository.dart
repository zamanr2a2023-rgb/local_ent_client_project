import '../entities/trip.dart';

abstract class TripAssignmentRepository {
  Future<String?> reassignTrip({
    required Trip trip,
    required String declinedDriverId,
    required int maxAttempts,
  });
}
