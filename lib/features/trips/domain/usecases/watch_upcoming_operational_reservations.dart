import 'dart:developer' as developer;

import '../entities/reservation.dart';
import '../repositories/reservation_repository.dart';

class WatchUpcomingOperationalReservations {
  WatchUpcomingOperationalReservations(this._reservationRepository);

  final ReservationRepository _reservationRepository;

  Stream<List<Reservation>> call() {
    developer.log(
      'A subscrever reservas operacionais futuras.',
      name: 'WatchUpcomingOperationalReservations',
    );
    return _reservationRepository.watchUpcomingOperationalReservations();
  }
}
