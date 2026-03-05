import '../entities/currency_fx_config.dart';
import '../repositories/currency_fx_repository.dart';

class SaveCurrencyFxConfig {
  const SaveCurrencyFxConfig(this._repository);

  final CurrencyFxRepository _repository;

  Future<void> call(CurrencyFxConfigDraft draft) {
    return _repository.saveConfig(draft);
  }
}
