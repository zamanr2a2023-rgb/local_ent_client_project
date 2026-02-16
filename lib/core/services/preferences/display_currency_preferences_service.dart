import 'dart:developer' as developer;

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/value_objects/money.dart';

class DisplayCurrencyPreferencesService {
  static const String _displayCurrencyKey = 'displayCurrencyCode';

  Future<CurrencyCode> read() async {
    final preferences = await SharedPreferences.getInstance();
    final code = preferences.getString(_displayCurrencyKey);
    if (code == null || code.trim().isEmpty) {
      developer.log(
        'Moeda de visualização não definida. A usar EUR.',
        name: 'DisplayCurrencyPreferencesService',
      );
      return CurrencyCode.eur;
    }
    try {
      final currency = CurrencyCode.fromCode(code);
      developer.log(
        'Moeda de visualização carregada: ${currency.code}.',
        name: 'DisplayCurrencyPreferencesService',
      );
      return currency;
    } catch (_) {
      developer.log(
        'Moeda persistida inválida ($code). A usar EUR.',
        name: 'DisplayCurrencyPreferencesService',
      );
      return CurrencyCode.eur;
    }
  }

  Future<void> write(CurrencyCode currency) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_displayCurrencyKey, currency.code);
    developer.log(
      'Moeda de visualização guardada: ${currency.code}.',
      name: 'DisplayCurrencyPreferencesService',
    );
  }
}
