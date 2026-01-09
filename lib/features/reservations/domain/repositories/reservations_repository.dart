import '../entities/reservation.dart';
import '../entities/reservation_availability.dart';
import '../../../trips/domain/entities/geo_point.dart';

abstract class ReservationsRepository {
  Future<Reservation> createReservation({
    required String clientId,
    required DateTime scheduledAt,
    required GeoPoint pickup,
    required GeoPoint destination,
    String? notes,
  });

  Future<Reservation> updateReservation(Reservation reservation);

  Future<ReservationAvailability> checkAvailability({
    required DateTime scheduledAt,
  });

  Future<List<Reservation>> dispatchDueReservations({
    required DateTime now,
  });

  Future<List<Reservation>> fetchReservations({
    required String clientId,
  });
}
