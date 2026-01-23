import '../entities/balance.dart';

abstract class BalanceRepository {
  Future<Balance?> fetchBalance(String clientId);

  Future<void> saveBalance(Balance balance);
}
