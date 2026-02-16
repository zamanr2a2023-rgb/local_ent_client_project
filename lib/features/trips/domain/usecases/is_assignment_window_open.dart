import '../entities/trip.dart';
import '../services/trip_assignment_acceptance_policy.dart';

class IsAssignmentWindowOpen {
  const IsAssignmentWindowOpen(this._policy);

  final TripAssignmentAcceptancePolicy _policy;

  bool call({
    required Trip trip,
    required DateTime now,
  }) {
    final assignedAt =
        trip.timestamps.driverAssignedAt ??
        trip.timestamps.requestedAt ??
        trip.timestamps.updatedAt;
    return _policy.isWithinWindow(assignedAt, now);
  }
}
