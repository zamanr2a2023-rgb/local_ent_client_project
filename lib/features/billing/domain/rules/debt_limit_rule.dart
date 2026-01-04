class DebtLimitRule {
  const DebtLimitRule({
    this.defaultDebtLimitCents = -2000,
  });

  final int defaultDebtLimitCents;

  bool canRequestTrip({
    required int balanceCents,
    int? debtLimitCents,
  }) {
    final effectiveDebtLimit = debtLimitCents ?? defaultDebtLimitCents;
    return balanceCents >= effectiveDebtLimit;
  }
}
