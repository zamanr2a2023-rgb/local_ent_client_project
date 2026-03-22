import '../entities/currency_fx_config.dart';
import '../repositories/currency_fx_repository.dart';

class GetCurrencyFxConfig {
  const GetCurrencyFxConfig(this._repository);

  final CurrencyFxRepository _repository;

  Future<CurrencyFxConfig?> call() {
    return _repository.fetchConfig();
  }
}
