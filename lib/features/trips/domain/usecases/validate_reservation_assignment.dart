import 'dart:developer' as developer;

import '../entities/trip_location.dart';
import '../repositories/trip_assignment_repository.dart';

class ValidateReservationAssignment {
  ValidateReservationAssignment(this._repository);

  final TripAssignmentRepository _repository;

  Future<bool> call({
    required String driverId,
    required DateTime scheduledAt,
    required TripLocation pickup,
    required TripLocation destination,
    String? excludeReservationId,
  }) async {
    developer.log(
      'A validar reserva para motorista $driverId às $scheduledAt.',
      name: 'ValidateReservationAssignment',
    );
    return _repository.isReservationAssignmentAvailable(
      driverId: driverId,
      scheduledAt: scheduledAt,
      pickup: pickup,
      destination: destination,
      excludeReservationId: excludeReservationId,
    );
  }
}
