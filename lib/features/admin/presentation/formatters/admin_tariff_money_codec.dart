import 'package:intl/intl.dart';

import '../../../../core/domain/value_objects/money.dart';

class AdminTariffMoneyCodec {
  const AdminTariffMoneyCodec();

  static const int maxAmountMinor = 999999999;

  String formatMinor({
    required int amountMinor,
    required CurrencyCode currency,
    required String locale,
  }) {
    if (amountMinor < 0) {
      return '';
    }
    final formatter = NumberFormat.currency(
      locale: locale,
      name: currency.code,
      symbol: currency.symbol,
      decimalDigits: currency.minorUnitExponent,
    );
    return formatter.format(amountMinor / currency.minorUnitFactor);
  }

  int? parseToMinor({
    required String raw,
    required CurrencyCode currency,
    required String locale,
  }) {
    final normalized = _normalizeRaw(
      raw: raw,
      currency: currency,
      locale: locale,
    );
    if (normalized == null) {
      return null;
    }

    final exponent = currency.minorUnitExponent;
    final scaleFactor = _pow10(exponent);
    var integerPart = BigInt.parse(normalized.integerPart);
    var fractionalMinor = BigInt.zero;

    if (exponent == 0) {
      if (normalized.fractionalPart.isNotEmpty &&
          normalized.fractionalPart.codeUnitAt(0) >= 53) {
        integerPart += BigInt.one;
      }
    } else if (normalized.fractionalPart.length <= exponent) {
      final paddedFraction = normalized.fractionalPart.padRight(exponent, '0');
      fractionalMinor = BigInt.parse(paddedFraction);
    } else {
      final keptFraction = normalized.fractionalPart.substring(0, exponent);
      final roundDigit = normalized.fractionalPart.codeUnitAt(exponent);
      fractionalMinor = BigInt.parse(keptFraction);
      if (roundDigit >= 53) {
        fractionalMinor += BigInt.one;
        if (fractionalMinor >= scaleFactor) {
          integerPart += BigInt.one;
          fractionalMinor -= scaleFactor;
        }
      }
    }

    final amountMinor = (integerPart * scaleFactor) + fractionalMinor;
    if (amountMinor > BigInt.from(maxAmountMinor)) {
      return null;
    }
    return amountMinor.toInt();
  }

  _NormalizedMoneyInput? _normalizeRaw({
    required String raw,
    required CurrencyCode currency,
    required String locale,
  }) {
    var sanitized = raw.trim();
    if (sanitized.isEmpty || sanitized.contains('-')) {
      return null;
    }

    sanitized = sanitized.replaceAll(currency.symbol, '');
    sanitized = sanitized.replaceAll(
      RegExp(currency.code, caseSensitive: false),
      '',
    );
    sanitized = sanitized.replaceAll(RegExp('[\\s\\u00A0\\u202F]'), '');

    if (sanitized.isEmpty ||
        sanitized.contains('-') ||
        RegExp(r'[^0-9\.,]').hasMatch(sanitized) ||
        !RegExp('[0-9]').hasMatch(sanitized)) {
      return null;
    }

    final hasDot = sanitized.contains('.');
    final hasComma = sanitized.contains(',');
    final allowDotDecimalFallback = locale.toLowerCase().startsWith('pt');

    var integerPart = '';
    var fractionalPart = '';

    if (hasDot && hasComma) {
      final decimalIndex = sanitized.lastIndexOf(',');
      integerPart = sanitized.substring(0, decimalIndex).replaceAll('.', '');
      integerPart = integerPart.replaceAll(',', '');
      fractionalPart = sanitized.substring(decimalIndex + 1);
      fractionalPart = fractionalPart.replaceAll('.', '').replaceAll(',', '');
    } else if (hasComma) {
      final decimalIndex = sanitized.lastIndexOf(',');
      integerPart = sanitized.substring(0, decimalIndex).replaceAll(',', '');
      fractionalPart = sanitized
          .substring(decimalIndex + 1)
          .replaceAll(',', '');
    } else if (hasDot) {
      if (!allowDotDecimalFallback && sanitized.split('.').length > 2) {
        return null;
      }
      final decimalIndex = sanitized.lastIndexOf('.');
      integerPart = sanitized.substring(0, decimalIndex).replaceAll('.', '');
      fractionalPart = sanitized
          .substring(decimalIndex + 1)
          .replaceAll('.', '');
    } else {
      integerPart = sanitized;
    }

    if (integerPart.isEmpty) {
      integerPart = '0';
    }

    if (!RegExp(r'^\d+$').hasMatch(integerPart) ||
        (fractionalPart.isNotEmpty &&
            !RegExp(r'^\d+$').hasMatch(fractionalPart))) {
      return null;
    }

    return _NormalizedMoneyInput(
      integerPart: integerPart,
      fractionalPart: fractionalPart,
    );
  }

  BigInt _pow10(int exponent) {
    var result = BigInt.one;
    for (var index = 0; index < exponent; index++) {
      result *= BigInt.from(10);
    }
    return result;
  }
}

class _NormalizedMoneyInput {
  const _NormalizedMoneyInput({
    required this.integerPart,
    required this.fractionalPart,
  });

  final String integerPart;
  final String fractionalPart;
}
