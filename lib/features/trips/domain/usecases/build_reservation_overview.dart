import '../entities/reservation.dart';
import '../entities/reservation_overview.dart';
import '../services/reservation_policy.dart';
import '../../../../core/time/clock.dart';

class BuildReservationOverview {
  BuildReservationOverview(this._policy, this._clock);

  final ReservationPolicy _policy;
  final Clock _clock;

  ReservationOverviewGroup call(List<Reservation> reservations) {
    final now = _clock.now();
    final upcoming = <ReservationOverview>[];
    final past = <ReservationOverview>[];
    for (final reservation in reservations) {
      final isUpcoming = _policy.isUpcoming(reservation, now);
      final overview = ReservationOverview(
        reservation: reservation,
        isUpcoming: isUpcoming,
        canEdit: _policy.canEdit(reservation, now),
        canCancel: _policy.canCancel(reservation, now),
      );
      if (isUpcoming) {
        upcoming.add(overview);
      } else {
        past.add(overview);
      }
    }
    return ReservationOverviewGroup(upcoming: upcoming, past: past);
  }
}
