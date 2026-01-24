import 'dart:developer' as developer;

import '../entities/reservation.dart';
import '../entities/reservation_draft.dart';
import '../entities/reservation_status.dart';
import '../repositories/reservation_repository.dart';
import '../services/reservation_id_generator.dart';

class CreateReservation {
  CreateReservation(this._reservationRepository, this._idGenerator);

  final ReservationRepository _reservationRepository;
  final ReservationIdGenerator _idGenerator;

  Future<Reservation> call({
    required String clientId,
    required ReservationDraft draft,
  }) async {
    final reservationId = _idGenerator.generateReservationId();
    final reservation = Reservation(
      id: reservationId,
      clientId: clientId,
      scheduledAt: draft.scheduledAt,
      status: ReservationStatus.scheduled,
      pickup: draft.pickup!,
      destination: draft.destination!,
      transportType: draft.transportType!,
    );
    developer.log(
      'A criar reserva $reservationId para cliente $clientId.',
      name: 'CreateReservation',
    );
    await _reservationRepository.createReservation(reservation);
    return reservation;
  }
}
