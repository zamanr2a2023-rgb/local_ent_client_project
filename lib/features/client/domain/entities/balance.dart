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
}
