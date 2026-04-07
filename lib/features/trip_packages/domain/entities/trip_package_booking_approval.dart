class TripPackageBookingApproval {
  const TripPackageBookingApproval({
    required this.requestedAt,
    required this.decidedAt,
    required this.decidedByUserId,
    required this.decidedByRole,
    required this.decision,
    required this.reason,
  });

  final DateTime? requestedAt;
  final DateTime? decidedAt;
  final String? decidedByUserId;
  final String? decidedByRole;
  final TripPackageBookingApprovalDecision decision;
  final String? reason;

  bool get isPending => decision == TripPackageBookingApprovalDecision.pending;
}

enum TripPackageBookingApprovalDecision {
  pending,
  approved,
  rejected,
}
