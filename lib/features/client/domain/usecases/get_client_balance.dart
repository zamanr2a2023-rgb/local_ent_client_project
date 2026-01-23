import '../entities/balance.dart';
import '../repositories/balance_repository.dart';

class GetClientBalance {
  final BalanceRepository repository;

  const GetClientBalance(this.repository);

  Future<Balance?> call(String clientId) {
    return repository.fetchBalance(clientId);
  }
}
