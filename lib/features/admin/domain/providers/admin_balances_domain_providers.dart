import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/admin_balances_repository.dart';
import '../usecases/apply_balance_adjustment.dart';
import '../usecases/watch_balance_adjustments.dart';
import '../usecases/watch_client_balances.dart';

final adminBalancesRepositoryProvider = Provider<AdminBalancesRepository>((
  ref,
) {
  throw UnimplementedError('AdminBalancesRepository deve ser fornecido.');
});

final watchClientBalancesProvider = Provider<WatchClientBalances>((ref) {
  return WatchClientBalances(ref.watch(adminBalancesRepositoryProvider));
});

final watchBalanceAdjustmentsProvider =
    Provider<WatchBalanceAdjustments>((ref) {
      return WatchBalanceAdjustments(
        ref.watch(adminBalancesRepositoryProvider),
      );
    });

final applyBalanceAdjustmentProvider = Provider<ApplyBalanceAdjustment>((ref) {
  return ApplyBalanceAdjustment(ref.watch(adminBalancesRepositoryProvider));
});
