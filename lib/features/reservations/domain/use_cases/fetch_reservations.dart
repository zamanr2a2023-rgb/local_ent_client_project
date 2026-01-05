import 'dart:developer';

import '../entities/reservation.dart';
import '../repositories/reservations_repository.dart';

class FetchReservationsUseCase {
  FetchReservationsUseCase(this._repository);

  final ReservationsRepository _repository;

  Future<List<Reservation>> execute(String clientId) async {
    log(
      'Fetching reservations for clientId=$clientId.',
      name: 'FetchReservationsUseCase',
    );
    return _repository.fetchReservations(clientId: clientId);
  }
}
