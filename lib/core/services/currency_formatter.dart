import 'dart:developer' as developer;

import 'package:intl/intl.dart';

import '../domain/value_objects/money.dart';
import 'currency_conversion_engine.dart';

class CurrencyFormatter {
  static const String defaultCurrencySymbol = '€';

  CurrencyFormatter({this.defaultCurrencyCode});

  static const CurrencyConversionEngine _conversionEngine =
      CurrencyConversionEngine();

  static CurrencyCode _displayCurrency = CurrencyCode.cve;
  static CurrencyFxRates? _fxRates;
  static String? _fxFallbackReason;
  static DateTime? _fxUpdatedAt;
  static int? _fxVersion;

  static CurrencyCode get displayCurrency => _displayCurrency;

  static void setDisplayCurrency(CurrencyCode currency) {
    _displayCurrency = currency;
    developer.log(
      'Moeda de visualização ativa: ${currency.code}.',
      name: 'CurrencyFormatter',
    );
  }

  static void setFxRuntime({
    required CurrencyFxRates? rates,
    required String? fallbackReason,
    required DateTime? updatedAt,
    required int? version,
  }) {
    _fxRates = rates;
    _fxFallbackReason = fallbackReason;
    _fxUpdatedAt = updatedAt;
    _fxVersion = version;
    developer.log(
      'Runtime FX atualizado: '
      'valid=${rates != null}, '
      'fallback=${fallbackReason ?? 'none'}, '
      'updatedAt=${updatedAt?.toIso8601String() ?? 'n/a'}, '
      'version=${version ?? -1}.',
      name: 'CurrencyFormatter',
    );
  }

  final CurrencyCode? defaultCurrencyCode;
  final Map<String, NumberFormat> _cachedFormats = {};

  NumberFormat forLocale(String locale, {CurrencyCode? overrideCurrencyCode}) {
    final selectedCurrency =
        overrideCurrencyCode ?? defaultCurrencyCode ?? _displayCurrency;
    final effectiveCurrency = _resolveEffectiveCurrency(selectedCurrency);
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
      decimalDigits: effectiveCurrency.minorUnitExponent,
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
    final selectedCurrency = currency ?? _displayCurrency;
    final effectiveCurrency = _resolveEffectiveCurrency(selectedCurrency);
    final convertedMinor = _convertMinor(
      amountMinor: money.amountMinor,
      fromCurrency: money.currency,
      toCurrency: effectiveCurrency,
    );
    return formatMinor(
      convertedMinor,
      locale: locale,
      sourceCurrency: effectiveCurrency,
      currency: effectiveCurrency,
    );
  }

  String formatMinor(
    int amountMinor, {
    required String locale,
    CurrencyCode sourceCurrency = CurrencyCode.eur,
    CurrencyCode? currency,
  }) {
    final selectedCurrency = currency ?? _displayCurrency;
    final effectiveCurrency = _resolveEffectiveCurrency(selectedCurrency);
    final convertedMinor = _convertMinor(
      amountMinor: amountMinor,
      fromCurrency: sourceCurrency,
      toCurrency: effectiveCurrency,
    );
    final decimalAmount = convertedMinor / effectiveCurrency.minorUnitFactor;
    return formatAmount(
      decimalAmount,
      locale: locale,
      currency: effectiveCurrency,
    );
  }

  int convertMinor({
    required int amountMinor,
    required CurrencyCode fromCurrency,
    required CurrencyCode toCurrency,
  }) {
    return _convertMinor(
      amountMinor: amountMinor,
      fromCurrency: fromCurrency,
      toCurrency: toCurrency,
    );
  }

  CurrencyCode resolveEffectiveDisplayCurrency([CurrencyCode? selected]) {
    return _resolveEffectiveCurrency(selected ?? _displayCurrency);
  }

  CurrencyCode _resolveEffectiveCurrency(CurrencyCode selectedCurrency) {
    if (selectedCurrency == CurrencyCode.cve ||
        selectedCurrency == CurrencyCode.usd) {
      if (_fxRates == null) {
        developer.log(
          'Fallback de moeda ativado para EUR '
          '(selected=${selectedCurrency.code}, '
          'reason=${_fxFallbackReason ?? 'missing'}, '
          'fxVersion=${_fxVersion ?? -1}, '
          'fxUpdatedAt=${_fxUpdatedAt?.toIso8601String() ?? 'n/a'}).',
          name: 'CurrencyFormatter',
        );
        return CurrencyCode.eur;
      }
    }
    return selectedCurrency;
  }

  int _convertMinor({
    required int amountMinor,
    required CurrencyCode fromCurrency,
    required CurrencyCode toCurrency,
  }) {
    if (fromCurrency == toCurrency) {
      return amountMinor;
    }
    final rates = _fxRates;
    if (rates == null) {
      return amountMinor;
    }
    try {
      return _conversionEngine.convertMinor(
        amountMinor: amountMinor,
        fromCurrency: fromCurrency,
        toCurrency: toCurrency,
        rates: rates,
      );
    } catch (_) {
      return amountMinor;
    }
  }
}

final euroCurrencyFormatter = CurrencyFormatter();
