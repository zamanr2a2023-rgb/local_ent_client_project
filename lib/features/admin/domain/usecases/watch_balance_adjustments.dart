import '../entities/balance_adjustment.dart';
import '../repositories/admin_balances_repository.dart';

class WatchBalanceAdjustments {
  WatchBalanceAdjustments(this._repository);

  final AdminBalancesRepository _repository;

  Stream<List<BalanceAdjustment>> call({String? clientId}) {
    return _repository.watchBalanceAdjustments(clientId: clientId);
  }
}
