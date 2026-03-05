import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/value_objects/money.dart';
import '../../../core/services/currency_formatter.dart';
import '../../../core/services/providers/display_currency_preferences_service_provider.dart';
import '../../../features/auth/application/providers/auth_domain_providers.dart';
import '../../../features/auth/application/providers/user_profile_domain_providers.dart';
import '../../../features/currency/application/providers/currency_fx_domain_providers.dart';
import '../../../features/currency/domain/entities/currency_fx_snapshot.dart';

final displayCurrencyControllerProvider =
    AsyncNotifierProvider<DisplayCurrencyController, CurrencyCode>(
      DisplayCurrencyController.new,
    );

final currencyFormatterRuntimeBinderProvider = Provider<void>((ref) {
  final fxAsync = ref.watch(currencyFxSnapshotProvider);
  fxAsync.whenData((snapshot) {
    CurrencyFormatter.setFxRuntime(
      rates: snapshot.rates,
      fallbackReason: _fallbackReasonLabel(snapshot.fallbackReason),
      updatedAt: snapshot.config?.updatedAt,
      version: snapshot.config?.version,
    );
  });
});

class DisplayCurrencyController extends AsyncNotifier<CurrencyCode> {
  static const Set<CurrencyCode> _supportedCurrencies = <CurrencyCode>{
    CurrencyCode.cve,
    CurrencyCode.eur,
    CurrencyCode.usd,
  };

  @override
  Future<CurrencyCode> build() async {
    final preferencesService = ref.read(
      displayCurrencyPreferencesServiceProvider,
    );
    final profileRepository = ref.read(userProfileRepositoryProvider);
    final localCurrency = await preferencesService.read();
    var resolvedCurrency = localCurrency;
    final uid = ref.read(getCurrentUserIdProvider)();
    if (uid != null && uid.isNotEmpty) {
      try {
        final profile = await profileRepository.fetchProfile(uid);
        final remoteCurrency = profile?.uiCurrency;
        if (remoteCurrency != null &&
            _supportedCurrencies.contains(remoteCurrency)) {
          resolvedCurrency = remoteCurrency;
          if (remoteCurrency != localCurrency) {
            await preferencesService.write(remoteCurrency);
          }
        } else {
          await profileRepository.updateUiCurrency(
            uid: uid,
            uiCurrency: resolvedCurrency,
          );
        }
      } catch (error, stackTrace) {
        developer.log(
          'Falha ao reconciliar uiCurrency no perfil.',
          name: 'DisplayCurrencyController',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
    CurrencyFormatter.setDisplayCurrency(resolvedCurrency);
    return resolvedCurrency;
  }

  Future<void> updateCurrency(CurrencyCode currency) async {
    final effectiveCurrency = _supportedCurrencies.contains(currency)
        ? currency
        : CurrencyCode.cve;
    developer.log(
      'Pedido para atualizar moeda de visualização para ${effectiveCurrency.code}.',
      name: 'DisplayCurrencyController',
    );
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final preferencesService = ref.read(
        displayCurrencyPreferencesServiceProvider,
      );
      await preferencesService.write(effectiveCurrency);
      CurrencyFormatter.setDisplayCurrency(effectiveCurrency);
      final uid = ref.read(getCurrentUserIdProvider)();
      if (uid != null && uid.isNotEmpty) {
        try {
          await ref
              .read(userProfileRepositoryProvider)
              .updateUiCurrency(
                uid: uid,
                uiCurrency: effectiveCurrency,
              );
        } catch (error, stackTrace) {
          developer.log(
            'Falha ao persistir uiCurrency no perfil.',
            name: 'DisplayCurrencyController',
            error: error,
            stackTrace: stackTrace,
          );
        }
      }
      return effectiveCurrency;
    });
  }
}

String? _fallbackReasonLabel(CurrencyFxFallbackReason? reason) {
  switch (reason) {
    case CurrencyFxFallbackReason.missingConfig:
      return 'missing_config';
    case CurrencyFxFallbackReason.invalidConfig:
      return 'invalid_config';
    case null:
      return null;
  }
}
