import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/value_objects/decimal_ratio.dart';
import '../../../../core/services/currency_conversion_engine.dart';
import '../../domain/entities/currency_fx_config.dart';
import '../../domain/entities/currency_fx_snapshot.dart';
import '../../domain/repositories/currency_fx_repository.dart';
import '../../domain/usecases/get_currency_fx_config.dart';
import '../../domain/usecases/save_currency_fx_config.dart';

final currencyFxRepositoryProvider = Provider<CurrencyFxRepository>((ref) {
  throw UnimplementedError('CurrencyFxRepository deve ser fornecido.');
});

final currencyFxConfigStreamProvider = StreamProvider<CurrencyFxConfig?>((
  ref,
) {
  return ref.watch(currencyFxRepositoryProvider).watchConfig();
});

final getCurrencyFxConfigProvider = Provider<GetCurrencyFxConfig>((ref) {
  return GetCurrencyFxConfig(ref.watch(currencyFxRepositoryProvider));
});

final currencyFxConfigProvider = FutureProvider<CurrencyFxConfig?>((ref) {
  return ref.watch(getCurrencyFxConfigProvider)();
});

final saveCurrencyFxConfigProvider = Provider<SaveCurrencyFxConfig>((ref) {
  return SaveCurrencyFxConfig(ref.watch(currencyFxRepositoryProvider));
});

final currencyFxSnapshotProvider = Provider<AsyncValue<CurrencyFxSnapshot>>((
  ref,
) {
  final configAsync = ref.watch(currencyFxConfigStreamProvider);
  return configAsync.whenData(_toSnapshot);
});

CurrencyFxSnapshot _toSnapshot(CurrencyFxConfig? config) {
  if (config == null) {
    return const CurrencyFxSnapshot(
      config: null,
      rates: null,
      isValid: false,
      fallbackReason: CurrencyFxFallbackReason.missingConfig,
    );
  }
  final cveToEur = DecimalRatio.parse(config.cveToEur, requirePositive: true);
  final cveToUsd = DecimalRatio.parse(config.cveToUsd, requirePositive: true);
  if (cveToEur == null || cveToUsd == null) {
    return CurrencyFxSnapshot(
      config: config,
      rates: null,
      isValid: false,
      fallbackReason: CurrencyFxFallbackReason.invalidConfig,
    );
  }
  return CurrencyFxSnapshot(
    config: config,
    rates: CurrencyFxRates(
      cveToEur: cveToEur,
      cveToUsd: cveToUsd,
    ),
    isValid: true,
  );
}
