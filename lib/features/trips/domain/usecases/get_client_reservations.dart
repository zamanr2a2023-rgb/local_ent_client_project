import 'dart:developer' as developer;

import '../entities/client_reservation_filter.dart';
import '../entities/reservation.dart';
import '../repositories/reservation_repository.dart';

class GetClientReservations {
  GetClientReservations(this._reservationRepository);

  final ReservationRepository _reservationRepository;

  Future<List<Reservation>> call(
    String clientId, {
    ClientReservationFilter? filter,
  }) async {
    developer.log(
      'A obter reservas para cliente $clientId.',
      name: 'GetClientReservations',
    );
    return _reservationRepository.fetchReservationsForClient(
      clientId,
      filter: filter,
    );
  }
}
