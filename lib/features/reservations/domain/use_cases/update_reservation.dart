import 'dart:developer';

import '../entities/reservation.dart';
import '../entities/reservation_availability.dart';
import '../repositories/reservations_repository.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../../../core/time/clock.dart';
import 'create_reservation.dart';

class UpdateReservationUseCase {
  UpdateReservationUseCase(this._repository, this._clock);

  final ReservationsRepository _repository;
  final Clock _clock;

  Future<Reservation> execute(UpdateReservationRequest request) async {
    log(
      'Reservation update started for reservationId=${request.reservation.id}.',
      name: 'UpdateReservationUseCase',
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
      final updated = request.reservation.copyWith(
        scheduledAt: request.scheduledAt,
        pickup: request.pickup,
        dropoff: request.destination,
      );
      final reservation = await _repository.updateReservation(updated);
      log(
        'Reservation updated with id=${reservation.id}.',
        name: 'UpdateReservationUseCase',
      );
      return reservation;
    } catch (error, stackTrace) {
      log(
        'Reservation update failed for reservationId=${request.reservation.id}.',
        name: 'UpdateReservationUseCase',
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

class UpdateReservationRequest {
  const UpdateReservationRequest({
    required this.reservation,
    required this.scheduledAt,
    required this.pickup,
    required this.destination,
  });

  final Reservation reservation;
  final DateTime scheduledAt;
  final GeoPoint pickup;
  final GeoPoint destination;
}
