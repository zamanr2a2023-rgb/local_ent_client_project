import 'dart:developer';

import '../entities/reservation.dart';
import '../entities/reservation_availability.dart';
import '../repositories/reservations_repository.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../../../core/time/clock.dart';

class CreateReservationUseCase {
  CreateReservationUseCase(this._repository, this._clock);

  final ReservationsRepository _repository;
  final Clock _clock;

  Future<Reservation> execute(CreateReservationRequest request) async {
    log(
      'Reservation creation started for clientId=${request.clientId}.',
      name: 'CreateReservationUseCase',
    );
    try {
      final now = _clock.now();
      if (!request.scheduledAt.isAfter(now)) {
        throw const ReservationValidationException(
          ReservationValidationFailure.pastTime,
        );
      }
      final availability = await _repository.checkAvailability(
        scheduledAt: request.scheduledAt,
      );
      _throwIfUnavailable(availability);
      final reservation = await _repository.createReservation(
        clientId: request.clientId,
        scheduledAt: request.scheduledAt,
        pickup: request.pickup,
        destination: request.destination,
        notes: request.notes,
      );
      log(
        'Reservation created with id=${reservation.id}.',
        name: 'CreateReservationUseCase',
      );
      return reservation;
    } catch (error, stackTrace) {
      log(
        'Reservation creation failed for clientId=${request.clientId}.',
        name: 'CreateReservationUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  void _throwIfUnavailable(ReservationAvailability availability) {
    if (!availability.driverAvailable) {
      throw const ReservationValidationException(
        ReservationValidationFailure.driverUnavailable,
      );
    }
    if (!availability.vehicleAvailable) {
      throw const ReservationValidationException(
        ReservationValidationFailure.vehicleUnavailable,
      );
    }
  }
}

class CreateReservationRequest {
  const CreateReservationRequest({
    required this.clientId,
    required this.scheduledAt,
    required this.pickup,
    required this.destination,
    this.notes,
  });

  final String clientId;
  final DateTime scheduledAt;
  final GeoPoint pickup;
  final GeoPoint destination;
  final String? notes;
}

enum ReservationValidationFailure {
  pastTime,
  driverUnavailable,
  vehicleUnavailable,
}

class ReservationValidationException implements Exception {
  const ReservationValidationException(this.reason);

  final ReservationValidationFailure reason;
}
