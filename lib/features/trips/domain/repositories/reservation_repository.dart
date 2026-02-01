import '../entities/reservation.dart';

abstract class ReservationRepository {
  Future<Reservation?> fetchReservation(String reservationId);

  Future<List<Reservation>> fetchReservationsForClient(String clientId);

  Future<List<Reservation>> fetchReservationsForDriver({
    required String driverId,
    required DateTime start,
    required DateTime end,
  });

  Future<void> createReservation(Reservation reservation);

  Future<void> updateReservation(Reservation reservation);
}
