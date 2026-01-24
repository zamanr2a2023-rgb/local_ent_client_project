import '../entities/balance.dart';
import '../repositories/balance_repository.dart';

class WatchClientBalance {
  WatchClientBalance(this._repository);

  final BalanceRepository _repository;

  Stream<Balance?> call(String clientId) {
    return _repository.watchBalance(clientId);
  }
}
