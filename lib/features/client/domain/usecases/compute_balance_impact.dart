import 'dart:developer' as developer;

import '../entities/balance.dart';
import '../entities/balance_impact.dart';

class ComputeBalanceImpact {
  const ComputeBalanceImpact();

  BalanceImpact call({
    required Balance balance,
    required int chargedCents,
    DateTime? chargeAppliedAt,
    DateTime? balanceUpdatedAt,
  }) {
    final isChargeApplied = _isChargeApplied(
      chargeAppliedAt: chargeAppliedAt,
      balanceUpdatedAt: balanceUpdatedAt,
    );
    final updatedBalanceCents = isChargeApplied
        ? balance.balanceMinor
        : balance.balanceMinor - chargedCents;
    developer.log(
      'Impacto no saldo calculado: ${balance.balanceMinor} -> '
      '$updatedBalanceCents (cobrado $chargedCents, aplicado: $isChargeApplied).',
      name: 'ComputeBalanceImpact',
    );
    return BalanceImpact(
      currentBalanceCents: balance.balanceMinor,
      chargedCents: chargedCents,
      updatedBalanceCents: updatedBalanceCents,
    );
  }

  bool _isChargeApplied({
    required DateTime? chargeAppliedAt,
    required DateTime? balanceUpdatedAt,
  }) {
    if (chargeAppliedAt == null || balanceUpdatedAt == null) {
      return false;
    }
    return !balanceUpdatedAt.isBefore(chargeAppliedAt);
  }
}
