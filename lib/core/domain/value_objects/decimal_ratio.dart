class DecimalRatio {
  DecimalRatio({
    required this.numerator,
    required this.denominator,
  }) : assert(denominator != BigInt.zero, 'Denominator cannot be zero.');

  final BigInt numerator;
  final BigInt denominator;

  bool get isPositive => numerator > BigInt.zero;

  double toDouble() {
    return numerator.toDouble() / denominator.toDouble();
  }

  DecimalRatio multiply(DecimalRatio other) {
    final nextNumerator = numerator * other.numerator;
    final nextDenominator = denominator * other.denominator;
    final gcd = _gcd(nextNumerator, nextDenominator);
    return DecimalRatio(
      numerator: nextNumerator ~/ gcd,
      denominator: nextDenominator ~/ gcd,
    );
  }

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

  static DecimalRatio fromNum(
    num value, {
    bool requirePositive = true,
    String fieldName = 'value',
  }) {
    if (!value.isFinite) {
      throw ArgumentError.value(value, fieldName, 'Value must be finite.');
    }
    final parsed = parse(value.toString(), requirePositive: requirePositive);
    if (parsed == null) {
      throw ArgumentError.value(
        value,
        fieldName,
        'Value must be a valid decimal ratio.',
      );
    }
    return parsed;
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
