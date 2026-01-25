import 'trip_surcharge_status.dart';

class TripSurchargeRequest {
  final TripSurchargeStatus status;
  final int amountCents;
  final String? reason;
  final DateTime? requestedAt;
  final DateTime? respondedAt;
  final String? requestedBy;
  final String? respondedBy;

  const TripSurchargeRequest({
    required this.status,
    required this.amountCents,
    this.reason,
    this.requestedAt,
    this.respondedAt,
    this.requestedBy,
    this.respondedBy,
  });

  const TripSurchargeRequest.none()
      : status = TripSurchargeStatus.none,
        amountCents = 0,
        reason = null,
        requestedAt = null,
        respondedAt = null,
        requestedBy = null,
        respondedBy = null;

  bool get isPending => status == TripSurchargeStatus.requested;

  bool get isApproved => status == TripSurchargeStatus.approved;
}
