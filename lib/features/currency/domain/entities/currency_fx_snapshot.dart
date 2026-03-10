import '../../../../core/services/currency_conversion_engine.dart';
import 'currency_fx_config.dart';

enum CurrencyFxFallbackReason {
  missingConfig,
  invalidConfig,
}

class CurrencyFxSnapshot {
  const CurrencyFxSnapshot({
    required this.config,
    required this.rates,
    required this.isValid,
    this.fallbackReason,
  });

  final CurrencyFxConfig? config;
  final CurrencyFxRates? rates;
  final bool isValid;
  final CurrencyFxFallbackReason? fallbackReason;
}
