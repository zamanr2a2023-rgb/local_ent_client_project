import '../../domain/value_objects/money.dart';
import '../../domain/value_objects/decimal_ratio.dart';
import 'validation_limits.dart';

typedef AppFieldValidator = String? Function(String? value);

class AppValidators {
  const AppValidators._();

  static AppFieldValidator requiredTrimmed({required String message}) {
    return (value) {
      if ((value ?? '').trim().isEmpty) {
        return message;
      }
      return null;
    };
  }

  static AppFieldValidator email({
    required String requiredMessage,
    required String invalidMessage,
    bool isRequired = true,
  }) {
    return (value) {
      final trimmed = (value ?? '').trim();
      if (trimmed.isEmpty) {
        return isRequired ? requiredMessage : null;
      }
      final isValid = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(trimmed);
      return isValid ? null : invalidMessage;
    };
  }

  static AppFieldValidator minLength({
    required int min,
    required String message,
    bool trim = true,
  }) {
    return (value) {
      final text = trim ? (value ?? '').trim() : (value ?? '');
      if (text.isEmpty || text.length >= min) {
        return null;
      }
      return message;
    };
  }

  static AppFieldValidator maxLength({
    required int max,
    required String message,
    bool trim = false,
  }) {
    return (value) {
      final text = trim ? (value ?? '').trim() : (value ?? '');
      if (text.length <= max) {
        return null;
      }
      return message;
    };
  }

  static AppFieldValidator intRange({
    required int min,
    required int max,
    required String requiredMessage,
    required String invalidMessage,
    required String outOfRangeMessage,
    bool isRequired = true,
  }) {
    return (value) {
      final trimmed = (value ?? '').trim();
      if (trimmed.isEmpty) {
        return isRequired ? requiredMessage : null;
      }
      final parsed = int.tryParse(trimmed);
      if (parsed == null) {
        return invalidMessage;
      }
      if (parsed < min || parsed > max) {
        return outOfRangeMessage;
      }
      return null;
    };
  }

  static AppFieldValidator decimalRange({
    required String minValue,
    required String maxValue,
    required String requiredMessage,
    required String invalidMessage,
    required String outOfRangeMessage,
    bool isRequired = true,
  }) {
    final minRatio = DecimalRatio.parse(minValue);
    final maxRatio = DecimalRatio.parse(maxValue);
    if (minRatio == null || maxRatio == null) {
      throw ArgumentError('Limites decimais inválidos.');
    }

    return (value) {
      final trimmed = (value ?? '').trim();
      if (trimmed.isEmpty) {
        return isRequired ? requiredMessage : null;
      }
      final parsed = parseDecimal(trimmed);
      if (parsed == null) {
        return invalidMessage;
      }
      final belowMin = _compareRatios(parsed, minRatio) < 0;
      final aboveMax = _compareRatios(parsed, maxRatio) > 0;
      if (belowMin || aboveMax) {
        return outOfRangeMessage;
      }
      return null;
    };
  }

  static AppFieldValidator phoneBasic({
    required String requiredMessage,
    required String invalidMessage,
    bool isRequired = true,
  }) {
    return (value) {
      final trimmed = (value ?? '').trim();
      if (trimmed.isEmpty) {
        return isRequired ? requiredMessage : null;
      }
      final allowed = RegExp(r'^[+0-9 ()-]+$').hasMatch(trimmed);
      if (!allowed) {
        return invalidMessage;
      }
      final digits = trimmed.replaceAll(RegExp('[^0-9]'), '');
      if (digits.length < ValidationLimits.phoneMinDigits ||
          digits.length > ValidationLimits.phoneMaxDigits) {
        return invalidMessage;
      }
      return null;
    };
  }

  static AppFieldValidator plateBasic({
    required String requiredMessage,
    required String invalidMessage,
    bool isRequired = true,
  }) {
    return (value) {
      final trimmed = (value ?? '').trim().toUpperCase();
      if (trimmed.isEmpty) {
        return isRequired ? requiredMessage : null;
      }
      if (trimmed.length < ValidationLimits.plateMinLength ||
          trimmed.length > ValidationLimits.plateMaxLength) {
        return invalidMessage;
      }
      final matchesPattern = RegExp(r'^[A-Z0-9][A-Z0-9 -]*$').hasMatch(trimmed);
      return matchesPattern ? null : invalidMessage;
    };
  }

  static AppFieldValidator timeHHmm({
    required String requiredMessage,
    required String invalidMessage,
    bool isRequired = true,
  }) {
    return (value) {
      final trimmed = (value ?? '').trim();
      if (trimmed.isEmpty) {
        return isRequired ? requiredMessage : null;
      }
      final isValid = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').hasMatch(trimmed);
      return isValid ? null : invalidMessage;
    };
  }

  static AppFieldValidator moneyAmount({
    required CurrencyCode currency,
    required String requiredMessage,
    required String invalidMessage,
    required String outOfRangeMessage,
    int minMinor = 1,
    int maxMinor = ValidationLimits.maxMoneyMinor,
    bool isRequired = true,
  }) {
    return (value) {
      final trimmed = (value ?? '').trim();
      if (trimmed.isEmpty) {
        return isRequired ? requiredMessage : null;
      }
      final parsed = parseMoneyToMinor(
        raw: trimmed,
        currency: currency,
        requirePositive: minMinor >= 0,
      );
      if (parsed == null) {
        return invalidMessage;
      }
      if (parsed < minMinor || parsed > maxMinor) {
        return outOfRangeMessage;
      }
      return null;
    };
  }

  static AppFieldValidator compose(List<AppFieldValidator> validators) {
    return (value) {
      for (final validator in validators) {
        final result = validator(value);
        if (result != null) {
          return result;
        }
      }
      return null;
    };
  }

  static DecimalRatio? parseDecimal(
    String raw, {
    bool requirePositive = false,
  }) {
    final normalized = normalizeDecimalInput(raw);
    if (normalized == null) {
      return null;
    }
    return DecimalRatio.parse(normalized, requirePositive: requirePositive);
  }

  static int? parseMoneyToMinor({
    required String raw,
    required CurrencyCode currency,
    bool requirePositive = true,
  }) {
    final sanitized = _stripCurrencyMarkers(raw: raw, currency: currency);
    final ratio = parseDecimal(sanitized, requirePositive: requirePositive);
    if (ratio == null) {
      return null;
    }
    final factor = BigInt.from(currency.minorUnitFactor);
    final numerator = ratio.numerator * factor;
    final rounded = _roundHalfUp(
      numerator: numerator,
      denominator: ratio.denominator,
    );
    if (rounded.abs() > BigInt.from(ValidationLimits.maxMoneyMinor)) {
      return null;
    }
    return rounded.toInt();
  }

  static String _stripCurrencyMarkers({
    required String raw,
    required CurrencyCode currency,
  }) {
    return raw
        .replaceAll(currency.symbol, '')
        .replaceAll(RegExp(currency.code, caseSensitive: false), '');
  }

  static double? parseDouble(
    String raw, {
    bool requirePositive = false,
  }) {
    final ratio = parseDecimal(raw, requirePositive: requirePositive);
    return ratio?.toDouble();
  }

  static String? normalizeDecimalInput(String raw) {
    var sanitized = raw.trim();
    if (sanitized.isEmpty) {
      return null;
    }
    sanitized = sanitized.replaceAll(RegExp(r'[\s\u00A0\u202F]'), '');
    if (!RegExp(r'^[0-9.,+\-]+$').hasMatch(sanitized)) {
      return null;
    }

    var sign = '';
    if (sanitized.startsWith('-')) {
      sign = '-';
      sanitized = sanitized.substring(1);
    } else if (sanitized.startsWith('+')) {
      sanitized = sanitized.substring(1);
    }
    if (sanitized.contains('-') || sanitized.contains('+')) {
      return null;
    }
    if (!RegExp(r'\d').hasMatch(sanitized)) {
      return null;
    }

    final lastDot = sanitized.lastIndexOf('.');
    final lastComma = sanitized.lastIndexOf(',');
    final decimalIndex = lastDot > lastComma ? lastDot : lastComma;

    String integerPart;
    String fractionalPart;
    if (decimalIndex >= 0) {
      integerPart = sanitized.substring(0, decimalIndex).replaceAll('.', '');
      integerPart = integerPart.replaceAll(',', '');
      fractionalPart = sanitized
          .substring(decimalIndex + 1)
          .replaceAll('.', '')
          .replaceAll(',', '');
    } else {
      integerPart = sanitized.replaceAll('.', '').replaceAll(',', '');
      fractionalPart = '';
    }

    if (integerPart.isEmpty) {
      integerPart = '0';
    }
    if (!RegExp(r'^\d+$').hasMatch(integerPart) ||
        (fractionalPart.isNotEmpty &&
            !RegExp(r'^\d+$').hasMatch(fractionalPart))) {
      return null;
    }
    if (fractionalPart.isEmpty) {
      return '$sign$integerPart';
    }
    return '$sign$integerPart.$fractionalPart';
  }

  static BigInt _roundHalfUp({
    required BigInt numerator,
    required BigInt denominator,
  }) {
    final isNegative = numerator.isNegative;
    final absNumerator = numerator.abs();
    final rounded =
        (absNumerator + (denominator ~/ BigInt.from(2))) ~/ denominator;
    return isNegative ? -rounded : rounded;
  }

  static int _compareRatios(DecimalRatio left, DecimalRatio right) {
    final leftScaled = left.numerator * right.denominator;
    final rightScaled = right.numerator * left.denominator;
    return leftScaled.compareTo(rightScaled);
  }
}
