import 'dart:developer' as developer;

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/value_objects/money.dart';

class DisplayCurrencyPreferencesService {
  static const String _displayCurrencyKey = 'displayCurrencyCode';
  static const Set<CurrencyCode> _supportedCurrencies = <CurrencyCode>{
    CurrencyCode.cve,
    CurrencyCode.eur,
    CurrencyCode.usd,
  };

  Future<CurrencyCode> read() async {
    final preferences = await SharedPreferences.getInstance();
    final code = preferences.getString(_displayCurrencyKey);
    if (code == null || code.trim().isEmpty) {
      developer.log(
        'Moeda de visualização não definida. A usar CVE.',
        name: 'DisplayCurrencyPreferencesService',
      );
      return CurrencyCode.cve;
    }
    try {
      final currency = CurrencyCode.fromCode(code);
      if (!_supportedCurrencies.contains(currency)) {
        developer.log(
          'Moeda persistida fora do escopo ($code). A usar CVE.',
          name: 'DisplayCurrencyPreferencesService',
        );
        return CurrencyCode.cve;
      }
      developer.log(
        'Moeda de visualização carregada: ${currency.code}.',
        name: 'DisplayCurrencyPreferencesService',
      );
      return currency;
    } catch (_) {
      developer.log(
        'Moeda persistida inválida ($code). A usar CVE.',
        name: 'DisplayCurrencyPreferencesService',
      );
      return CurrencyCode.cve;
    }
  }

  Future<void> write(CurrencyCode currency) async {
    if (!_supportedCurrencies.contains(currency)) {
      developer.log(
        'Ignorar persistência de moeda fora do escopo: ${currency.code}.',
        name: 'DisplayCurrencyPreferencesService',
      );
      return;
    }
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_displayCurrencyKey, currency.code);
    developer.log(
      'Moeda de visualização guardada: ${currency.code}.',
      name: 'DisplayCurrencyPreferencesService',
    );
  }
}
