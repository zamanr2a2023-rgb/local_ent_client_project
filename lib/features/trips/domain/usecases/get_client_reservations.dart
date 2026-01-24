import 'dart:developer' as developer;

import '../entities/reservation.dart';
import '../repositories/reservation_repository.dart';

class GetClientReservations {
  GetClientReservations(this._reservationRepository);

  final ReservationRepository _reservationRepository;

  Future<List<Reservation>> call(String clientId) async {
    developer.log(
      'A obter reservas para cliente $clientId.',
      name: 'GetClientReservations',
    );
    return _reservationRepository.fetchReservationsForClient(clientId);
  }
}
