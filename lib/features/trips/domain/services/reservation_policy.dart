import '../entities/reservation.dart';
import '../entities/reservation_status.dart';

class ReservationPolicy {
  const ReservationPolicy();

  bool isUpcoming(Reservation reservation, DateTime now) {
    return reservation.scheduledAt.isAfter(now) &&
        reservation.status != ReservationStatus.cancelled &&
        reservation.status != ReservationStatus.failed &&
        reservation.status != ReservationStatus.completed;
  }

  bool canEdit(Reservation reservation, DateTime now) {
    return reservation.status == ReservationStatus.scheduled &&
        reservation.scheduledAt.isAfter(now);
  }

  bool canCancel(Reservation reservation, DateTime now) {
    if (reservation.scheduledAt.isBefore(now)) {
      return false;
    }
    return reservation.status == ReservationStatus.scheduled ||
        reservation.status == ReservationStatus.pending ||
        reservation.status == ReservationStatus.confirmed;
  }
}
