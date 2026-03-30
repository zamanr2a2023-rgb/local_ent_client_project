import 'dart:developer' as developer;

import '../entities/reservation.dart';
import '../entities/reservation_draft.dart';
import '../entities/reservation_source.dart';
import '../entities/reservation_status.dart';
import '../repositories/reservation_repository.dart';
import '../services/reservation_id_generator.dart';

class CreateReservation {
  CreateReservation(this._reservationRepository, this._idGenerator);

  final ReservationRepository _reservationRepository;
  final ReservationIdGenerator _idGenerator;

  Future<Reservation> call({
    required String clientId,
    required String createdByUserId,
    required String createdByRole,
    required ReservationDraft draft,
  }) async {
    final assignedDriverId = draft.assignedDriverId?.trim();
    if (assignedDriverId == null || assignedDriverId.isEmpty) {
      throw ArgumentError('assignedDriverId é obrigatório.');
    }
    if (draft.pickup == null ||
        draft.destination == null ||
        draft.transportType == null) {
      throw ArgumentError('Rascunho de reserva incompleto.');
    }
    final reservationId = _idGenerator.generateReservationId();
    final reservation = Reservation(
      id: reservationId,
      source: ReservationSource.internalStaff,
      clientId: clientId,
      assignedDriverId: assignedDriverId,
      scheduledAt: draft.scheduledAt,
      status: ReservationStatus.scheduled,
      pickup: draft.pickup!,
      destination: draft.destination!,
      transportType: draft.transportType!,
      createdByUserId: createdByUserId,
      createdByRole: createdByRole,
    );
    developer.log(
      'A criar reserva $reservationId para cliente $clientId '
      'com motorista planeado $assignedDriverId por $createdByRole.',
      name: 'CreateReservation',
    );
    await _reservationRepository.createReservation(reservation);
    return reservation;
  }
}
