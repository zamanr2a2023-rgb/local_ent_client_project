import '../entities/client_balance_summary.dart';
import '../repositories/admin_balances_repository.dart';

class WatchClientBalances {
  WatchClientBalances(this._repository);

  final AdminBalancesRepository _repository;

  Stream<List<ClientBalanceSummary>> call() {
    return _repository.watchClientBalances();
  }
}
