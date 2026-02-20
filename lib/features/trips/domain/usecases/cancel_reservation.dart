import 'dart:developer' as developer;

import '../entities/reservation.dart';
import '../entities/reservation_status.dart';
import '../repositories/reservation_repository.dart';

class CancelReservation {
  CancelReservation(this._reservationRepository);

  final ReservationRepository _reservationRepository;

  Future<Reservation> call(Reservation reservation) async {
    final updated = Reservation(
      id: reservation.id,
      clientId: reservation.clientId,
      scheduledAt: reservation.scheduledAt,
      status: ReservationStatus.cancelled,
      pickup: reservation.pickup,
      destination: reservation.destination,
      transportType: reservation.transportType,
      assignedDriverId: reservation.assignedDriverId,
      recurrence: reservation.recurrence,
      createdAt: reservation.createdAt,
      updatedAt: reservation.updatedAt,
    );
    developer.log(
      'A cancelar reserva ${reservation.id}.',
      name: 'CancelReservation',
    );
    await _reservationRepository.updateReservation(updated);
    return updated;
  }
}
