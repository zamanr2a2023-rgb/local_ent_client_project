class BalanceImpact {
  final int currentBalanceCents;
  final int chargedCents;
  final int updatedBalanceCents;

  const BalanceImpact({
    required this.currentBalanceCents,
    required this.chargedCents,
    required this.updatedBalanceCents,
  });
}
