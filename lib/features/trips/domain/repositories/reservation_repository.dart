import '../entities/reservation.dart';

abstract class ReservationRepository {
  Future<Reservation?> fetchReservation(String reservationId);

  Future<void> createReservation(Reservation reservation);
}
