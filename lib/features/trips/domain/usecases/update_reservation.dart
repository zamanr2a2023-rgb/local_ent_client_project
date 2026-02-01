import 'dart:developer' as developer;

import '../entities/reservation.dart';
import '../repositories/reservation_repository.dart';

class UpdateReservation {
  UpdateReservation(this._reservationRepository);

  final ReservationRepository _reservationRepository;

  Future<void> call(Reservation reservation) async {
    developer.log(
      'A atualizar reserva ${reservation.id}.',
      name: 'UpdateReservation',
    );
    await _reservationRepository.updateReservation(reservation);
  }
}
