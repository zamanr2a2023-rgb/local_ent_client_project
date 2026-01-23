class Balance {
  final String clientId;
  final int balanceCents;
  final int debtLimitCents;
  final DateTime? updatedAt;

  const Balance({
    required this.clientId,
    required this.balanceCents,
    this.debtLimitCents = -2000,
    this.updatedAt,
  });

  double get balanceAmount => balanceCents / 100;

  double get debtLimitAmount => debtLimitCents / 100;

  bool get isBlockedByDebtLimit => balanceCents <= debtLimitCents;
}
