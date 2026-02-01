class BalanceAdjustment {
  const BalanceAdjustment({
    required this.id,
    required this.clientId,
    required this.adminId,
    required this.deltaCents,
    required this.reason,
    required this.createdAt,
  });

  final String id;
  final String clientId;
  final String adminId;
  final int deltaCents;
  final String reason;
  final DateTime? createdAt;

  double get deltaAmount => deltaCents / 100;

  bool get isCredit => deltaCents >= 0;
}
