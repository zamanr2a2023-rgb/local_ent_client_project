import 'dart:developer' as developer;

import '../entities/balance.dart';
import '../entities/balance_impact.dart';

class ComputeBalanceImpact {
  const ComputeBalanceImpact();

  BalanceImpact call({
    required Balance balance,
    required int chargedMinor,
    DateTime? chargeAppliedAt,
    DateTime? balanceUpdatedAt,
  }) {
    final isChargeApplied = _isChargeApplied(
      chargeAppliedAt: chargeAppliedAt,
      balanceUpdatedAt: balanceUpdatedAt,
    );
    final updatedBalanceMinor = isChargeApplied
        ? balance.balanceMinor
        : balance.balanceMinor - chargedMinor;
    developer.log(
      'Impacto no saldo calculado: ${balance.balanceMinor} -> '
      '$updatedBalanceMinor (cobrado $chargedMinor, aplicado: $isChargeApplied).',
      name: 'ComputeBalanceImpact',
    );
    return BalanceImpact(
      currentBalanceMinor: balance.balanceMinor,
      chargedMinor: chargedMinor,
      updatedBalanceMinor: updatedBalanceMinor,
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
