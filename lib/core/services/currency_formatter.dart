import 'dart:developer' as developer;

import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter({
    this.currencyCode = defaultCurrencyCode,
    this.symbol = defaultCurrencySymbol,
  });

  static const String defaultCurrencyCode = 'EUR';
  static const String defaultCurrencySymbol = '€';

  final String currencyCode;
  final String symbol;
  final Map<String, NumberFormat> _cachedFormats = {};

  NumberFormat forLocale(String locale) {
    final cached = _cachedFormats[locale];
    if (cached != null) {
      return cached;
    }
    developer.log(
      'A criar formatador de moeda para $locale ($currencyCode).',
      name: 'CurrencyFormatter',
    );
    final formatter = NumberFormat.currency(
      locale: locale,
      name: currencyCode,
      symbol: symbol,
    );
    _cachedFormats[locale] = formatter;
    return formatter;
  }

  String formatAmount(num amount, {required String locale}) {
    return forLocale(locale).format(amount);
  }

  String formatCents(int amountCents, {required String locale}) {
    return formatAmount(amountCents / 100, locale: locale);
  }
}

final euroCurrencyFormatter = CurrencyFormatter();
