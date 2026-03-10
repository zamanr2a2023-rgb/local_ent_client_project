import '../entities/currency_fx_config.dart';

abstract class CurrencyFxRepository {
  Future<CurrencyFxConfig?> fetchConfig();

  Stream<CurrencyFxConfig?> watchConfig();

  Future<void> saveConfig(CurrencyFxConfigDraft draft);
}
