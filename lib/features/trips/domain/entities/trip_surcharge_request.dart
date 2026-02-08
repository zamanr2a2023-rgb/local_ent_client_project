import '../../../../core/domain/value_objects/money.dart';
import 'trip_surcharge_status.dart';

class TripSurchargeRequest {
  final TripSurchargeStatus status;
  final Money amount;
  final String? reason;
  final DateTime? requestedAt;
  final DateTime? respondedAt;
  final String? requestedBy;
  final String? respondedBy;

  const TripSurchargeRequest({
    required this.status,
    required this.amount,
    this.reason,
    this.requestedAt,
    this.respondedAt,
    this.requestedBy,
    this.respondedBy,
  });

  const TripSurchargeRequest.none()
      : status = TripSurchargeStatus.none,
        amount = const Money(amountMinor: 0, currency: CurrencyCode.eur),
        reason = null,
        requestedAt = null,
        respondedAt = null,
        requestedBy = null,
        respondedBy = null;

  int get amountCents => amount.amountMinor;

  bool get isPending => status == TripSurchargeStatus.requested;

  bool get isApproved => status == TripSurchargeStatus.approved;
}
