import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/admin_balances_repository.dart';
import '../../domain/usecases/apply_balance_adjustment.dart';
import '../../domain/usecases/watch_balance_adjustments.dart';
import '../../domain/usecases/watch_client_balances.dart';

final adminBalancesRepositoryProvider = Provider<AdminBalancesRepository>((
  ref,
) {
  throw UnimplementedError('AdminBalancesRepository deve ser fornecido.');
});

final watchClientBalancesProvider = Provider<WatchClientBalances>((ref) {
  return WatchClientBalances(ref.watch(adminBalancesRepositoryProvider));
});

final watchBalanceAdjustmentsProvider = Provider<WatchBalanceAdjustments>((
  ref,
) {
  return WatchBalanceAdjustments(
    ref.watch(adminBalancesRepositoryProvider),
  );
});

final applyBalanceAdjustmentProvider = Provider<ApplyBalanceAdjustment>((ref) {
  return ApplyBalanceAdjustment(ref.watch(adminBalancesRepositoryProvider));
});
