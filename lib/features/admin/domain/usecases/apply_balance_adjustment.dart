import '../entities/balance_adjustment_draft.dart';
import '../repositories/admin_balances_repository.dart';

class ApplyBalanceAdjustment {
  ApplyBalanceAdjustment(this._repository);

  final AdminBalancesRepository _repository;

  Future<void> call(BalanceAdjustmentDraft draft) {
    return _repository.applyBalanceAdjustment(draft);
  }
}
