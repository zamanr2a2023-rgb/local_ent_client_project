import '../entities/balance_adjustment.dart';
import '../entities/balance_adjustment_draft.dart';
import '../entities/client_balance_summary.dart';

abstract class AdminBalancesRepository {
  Stream<List<ClientBalanceSummary>> watchClientBalances();

  Stream<List<BalanceAdjustment>> watchBalanceAdjustments({
    String? clientId,
  });

  Future<void> applyBalanceAdjustment(BalanceAdjustmentDraft draft);
}
