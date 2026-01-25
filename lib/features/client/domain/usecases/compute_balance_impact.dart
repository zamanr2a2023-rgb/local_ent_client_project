import 'dart:developer' as developer;

import '../entities/balance.dart';
import '../entities/balance_impact.dart';

class ComputeBalanceImpact {
  const ComputeBalanceImpact();

  BalanceImpact call({
    required Balance balance,
    required int chargedCents,
  }) {
    final updatedBalanceCents = balance.balanceCents - chargedCents;
    developer.log(
      'Impacto no saldo calculado: ${balance.balanceCents} -> '
      '$updatedBalanceCents (cobrado $chargedCents).',
      name: 'ComputeBalanceImpact',
    );
    return BalanceImpact(
      currentBalanceCents: balance.balanceCents,
      chargedCents: chargedCents,
      updatedBalanceCents: updatedBalanceCents,
    );
  }
}
