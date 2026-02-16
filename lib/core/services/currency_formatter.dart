import 'dart:developer' as developer;

import 'package:intl/intl.dart';

import '../domain/value_objects/money.dart';

class CurrencyFormatter {
  static const String defaultCurrencySymbol = '€';

  CurrencyFormatter({this.defaultCurrencyCode});

  static CurrencyCode _displayCurrency = CurrencyCode.eur;

  static CurrencyCode get displayCurrency => _displayCurrency;

  static void setDisplayCurrency(CurrencyCode currency) {
    _displayCurrency = currency;
    developer.log(
      'Moeda de visualização ativa: ${currency.code}.',
      name: 'CurrencyFormatter',
    );
  }

  final CurrencyCode? defaultCurrencyCode;
  final Map<String, NumberFormat> _cachedFormats = {};

  NumberFormat forLocale(String locale, {CurrencyCode? overrideCurrencyCode}) {
    final effectiveCurrency =
        overrideCurrencyCode ?? defaultCurrencyCode ?? _displayCurrency;
    final cacheKey = '$locale-${effectiveCurrency.code}';
    final cached = _cachedFormats[cacheKey];
    if (cached != null) {
      return cached;
    }
    developer.log(
      'A criar formatador de moeda para $locale (${effectiveCurrency.code}).',
      name: 'CurrencyFormatter',
    );
    final formatter = NumberFormat.currency(
      locale: locale,
      name: effectiveCurrency.code,
      symbol: effectiveCurrency.symbol,
    );
    _cachedFormats[cacheKey] = formatter;
    return formatter;
  }

  String formatAmount(
    num amount, {
    required String locale,
    CurrencyCode? currency,
  }) {
    return forLocale(locale, overrideCurrencyCode: currency).format(amount);
  }

  String formatMoney(
    Money money, {
    required String locale,
    CurrencyCode? currency,
  }) {
    return formatMinor(
      money.amountMinor,
      locale: locale,
      currency: currency ?? money.currency,
    );
  }

  String formatMinor(
    int amountMinor, {
    required String locale,
    CurrencyCode? currency,
  }) {
    final effectiveCurrency = currency ?? _displayCurrency;
    final decimalAmount = amountMinor / effectiveCurrency.minorUnitFactor;
    return formatAmount(
      decimalAmount,
      locale: locale,
      currency: effectiveCurrency,
    );
  }
}

final euroCurrencyFormatter = CurrencyFormatter();
