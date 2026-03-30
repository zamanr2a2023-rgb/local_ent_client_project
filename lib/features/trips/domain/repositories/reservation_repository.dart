import '../entities/reservation.dart';

abstract class ReservationRepository {
  Future<Reservation?> fetchReservation(String reservationId);

  Future<List<Reservation>> fetchReservationsForDriver({
    required String driverId,
    required DateTime start,
    required DateTime end,
  });

  Stream<List<Reservation>> watchUpcomingOperationalReservations();

  Future<void> createReservation(Reservation reservation);

  Future<void> updateReservation(Reservation reservation);
}
