class BalanceAdjustmentDraft {
  const BalanceAdjustmentDraft({
    required this.clientId,
    required this.adminId,
    required this.deltaCents,
    required this.reason,
  });

  final String clientId;
  final String adminId;
  final int deltaCents;
  final String reason;
}
