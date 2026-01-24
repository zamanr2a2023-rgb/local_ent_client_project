import '../entities/reservation.dart';

abstract class ReservationRepository {
  Future<Reservation?> fetchReservation(String reservationId);

  Future<List<Reservation>> fetchReservationsForClient(String clientId);

  Future<void> createReservation(Reservation reservation);

  Future<void> updateReservation(Reservation reservation);
}
