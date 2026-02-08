import 'dart:developer' as developer;

import 'package:intl/intl.dart';

import '../domain/value_objects/money.dart';

class CurrencyFormatter {
  static const String defaultCurrencySymbol = "€";

  CurrencyFormatter({
    this.currencyCode = CurrencyCode.eur,
  });

  final CurrencyCode currencyCode;
  final Map<String, NumberFormat> _cachedFormats = {};

  NumberFormat forLocale(String locale, {CurrencyCode? overrideCurrencyCode}) {
    final effectiveCurrency = overrideCurrencyCode ?? currencyCode;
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

  String formatAmount(num amount, {required String locale, CurrencyCode? currency}) {
    return forLocale(locale, overrideCurrencyCode: currency).format(amount);
  }

  String formatMoney(Money money, {required String locale}) {
    return formatAmount(money.amount, locale: locale, currency: money.currency);
  }

  String formatMinor(
    int amountMinor, {
    required String locale,
    CurrencyCode? currency,
  }) {
    return formatAmount(amountMinor / 100, locale: locale, currency: currency);
  }
}

final euroCurrencyFormatter = CurrencyFormatter();
