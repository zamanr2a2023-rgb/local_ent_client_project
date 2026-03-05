import '../entities/client_reservation_filter.dart';
import '../entities/reservation.dart';
import '../entities/recurring_reservation_series_cancel_request.dart';
import '../entities/recurring_reservation_series_request.dart';
import '../entities/recurring_reservation_series_result.dart';

abstract class ReservationRepository {
  Future<Reservation?> fetchReservation(String reservationId);

  Future<List<Reservation>> fetchReservationsForClient(
    String clientId, {
    ClientReservationFilter? filter,
  });

  Future<List<Reservation>> fetchReservationsForDriver({
    required String driverId,
    required DateTime start,
    required DateTime end,
  });

  Future<void> createReservation(Reservation reservation);

  Future<void> updateReservation(Reservation reservation);

  Future<RecurringReservationSeriesResult> createRecurringReservationSeries({
    required RecurringReservationSeriesRequest request,
  });

  Future<RecurringReservationSeriesResult> updateRecurringReservationSeries({
    required RecurringReservationSeriesRequest request,
  });

  Future<RecurringReservationSeriesResult> cancelRecurringReservationSeries({
    required RecurringReservationSeriesCancelRequest request,
  });
}
