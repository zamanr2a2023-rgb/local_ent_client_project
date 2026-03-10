import '../domain/value_objects/money.dart';

class DecimalRatio {
  DecimalRatio({
    required this.numerator,
    required this.denominator,
  }) : assert(denominator != BigInt.zero, 'Denominator cannot be zero.');

  final BigInt numerator;
  final BigInt denominator;

  bool get isPositive => numerator > BigInt.zero;

  static DecimalRatio? parse(
    String raw, {
    bool requirePositive = true,
  }) {
    final normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty || !RegExp(r'^\d+(\.\d+)?$').hasMatch(normalized)) {
      return null;
    }
    final parts = normalized.split('.');
    final integerPart = parts.first;
    final fractionalPart = parts.length > 1 ? parts[1] : '';
    final digits = '$integerPart$fractionalPart';
    if (digits.isEmpty || !RegExp(r'^\d+$').hasMatch(digits)) {
      return null;
    }
    final numerator = BigInt.parse(digits);
    final denominator = _pow10(fractionalPart.length);
    if (requirePositive && numerator <= BigInt.zero) {
      return null;
    }
    final gcd = _gcd(numerator, denominator);
    return DecimalRatio(
      numerator: numerator ~/ gcd,
      denominator: denominator ~/ gcd,
    );
  }

  static BigInt _pow10(int exponent) {
    var result = BigInt.one;
    for (var index = 0; index < exponent; index++) {
      result *= BigInt.from(10);
    }
    return result;
  }

  static BigInt _gcd(BigInt a, BigInt b) {
    var left = a.abs();
    var right = b.abs();
    while (right != BigInt.zero) {
      final temp = left % right;
      left = right;
      right = temp;
    }
    return left == BigInt.zero ? BigInt.one : left;
  }
}

class CurrencyFxRates {
  const CurrencyFxRates({
    required this.cveToEur,
    required this.cveToUsd,
  });

  final DecimalRatio cveToEur;
  final DecimalRatio cveToUsd;
}

class CurrencyConversionEngine {
  const CurrencyConversionEngine();

  int convertMinor({
    required int amountMinor,
    required CurrencyCode fromCurrency,
    required CurrencyCode toCurrency,
    required CurrencyFxRates rates,
  }) {
    if (fromCurrency == toCurrency) {
      return amountMinor;
    }

    final fromFactor = BigInt.from(fromCurrency.minorUnitFactor);
    final toFactor = BigInt.from(toCurrency.minorUnitFactor);
    final sourceMinor = BigInt.from(amountMinor);

    final ratio = _conversionRatio(
      fromCurrency: fromCurrency,
      toCurrency: toCurrency,
      rates: rates,
    );

    final numerator = sourceMinor * toFactor * ratio.numerator;
    final denominator = fromFactor * ratio.denominator;
    return _divideAndRoundHalfUp(numerator, denominator);
  }

  DecimalRatio _conversionRatio({
    required CurrencyCode fromCurrency,
    required CurrencyCode toCurrency,
    required CurrencyFxRates rates,
  }) {
    if (fromCurrency == CurrencyCode.eur && toCurrency == CurrencyCode.cve) {
      // EUR -> CVE = 1 / (EUR per CVE)
      return DecimalRatio(
        numerator: rates.cveToEur.denominator,
        denominator: rates.cveToEur.numerator,
      );
    }
    if (fromCurrency == CurrencyCode.eur && toCurrency == CurrencyCode.usd) {
      // EUR -> USD = (USD per CVE) / (EUR per CVE)
      return DecimalRatio(
        numerator: rates.cveToUsd.numerator * rates.cveToEur.denominator,
        denominator: rates.cveToUsd.denominator * rates.cveToEur.numerator,
      );
    }
    if (fromCurrency == CurrencyCode.cve && toCurrency == CurrencyCode.eur) {
      return rates.cveToEur;
    }
    if (fromCurrency == CurrencyCode.usd && toCurrency == CurrencyCode.eur) {
      // USD -> EUR = (EUR per CVE) / (USD per CVE)
      return DecimalRatio(
        numerator: rates.cveToEur.numerator * rates.cveToUsd.denominator,
        denominator: rates.cveToEur.denominator * rates.cveToUsd.numerator,
      );
    }
    if (fromCurrency == CurrencyCode.cve && toCurrency == CurrencyCode.usd) {
      // CVE -> USD
      return rates.cveToUsd;
    }
    if (fromCurrency == CurrencyCode.usd && toCurrency == CurrencyCode.cve) {
      // USD -> CVE = 1 / (USD per CVE)
      return DecimalRatio(
        numerator: rates.cveToUsd.denominator,
        denominator: rates.cveToUsd.numerator,
      );
    }

    throw UnsupportedError(
      'Unsupported conversion: ${fromCurrency.code} -> ${toCurrency.code}.',
    );
  }

  int _divideAndRoundHalfUp(BigInt numerator, BigInt denominator) {
    if (denominator <= BigInt.zero) {
      throw ArgumentError.value(
        denominator,
        'denominator',
        'Denominator must be positive.',
      );
    }
    final isNegative = numerator.isNegative;
    final absNumerator = numerator.abs();
    final halfDenominator = denominator ~/ BigInt.from(2);
    final quotient = (absNumerator + halfDenominator) ~/ denominator;
    final signed = isNegative ? -quotient : quotient;
    return signed.toInt();
  }
}
