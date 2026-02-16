import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/value_objects/money.dart';
import '../../../core/services/currency_formatter.dart';
import '../../../core/services/providers/display_currency_preferences_service_provider.dart';

final displayCurrencyControllerProvider =
    AutoDisposeAsyncNotifierProvider<DisplayCurrencyController, CurrencyCode>(
      DisplayCurrencyController.new,
    );

class DisplayCurrencyController extends AutoDisposeAsyncNotifier<CurrencyCode> {
  @override
  Future<CurrencyCode> build() async {
    final currency = await ref
        .read(displayCurrencyPreferencesServiceProvider)
        .read();
    CurrencyFormatter.setDisplayCurrency(currency);
    return currency;
  }

  Future<void> updateCurrency(CurrencyCode currency) async {
    developer.log(
      'Pedido para atualizar moeda de visualização para ${currency.code}.',
      name: 'DisplayCurrencyController',
    );
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(displayCurrencyPreferencesServiceProvider).write(currency);
      CurrencyFormatter.setDisplayCurrency(currency);
      return currency;
    });
  }
}
