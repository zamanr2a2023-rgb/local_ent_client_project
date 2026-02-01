import 'trip_payment_status.dart';

class TripPayment {
  final TripPaymentStatus status;
  final DateTime? pendingAt;
  final DateTime? paidAt;
  final DateTime? failedAt;

  const TripPayment({
    required this.status,
    this.pendingAt,
    this.paidAt,
    this.failedAt,
  });

  const TripPayment.none()
      : status = TripPaymentStatus.none,
        pendingAt = null,
        paidAt = null,
        failedAt = null;

  bool get isPending => status == TripPaymentStatus.pending;

  bool get isPaid => status == TripPaymentStatus.paid;

  bool get isFailed => status == TripPaymentStatus.failed;
}
