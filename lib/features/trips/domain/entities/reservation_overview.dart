import 'reservation.dart';

class ReservationOverview {
  const ReservationOverview({
    required this.reservation,
    required this.isUpcoming,
    required this.canEdit,
    required this.canCancel,
  });

  final Reservation reservation;
  final bool isUpcoming;
  final bool canEdit;
  final bool canCancel;
}

class ReservationOverviewGroup {
  const ReservationOverviewGroup({
    required this.upcoming,
    required this.past,
  });

  final List<ReservationOverview> upcoming;
  final List<ReservationOverview> past;
}
