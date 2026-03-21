import '../../../../core/domain/value_objects/decimal_ratio.dart';

class PricingMultiplierMath {
  const PricingMultiplierMath();

  int applyCeil({
    required int amountMinor,
    required num multiplier,
  }) {
    final ratio = DecimalRatio.fromNum(multiplier, fieldName: 'multiplier');
    return _divideCeil(
      BigInt.from(amountMinor) * ratio.numerator,
      ratio.denominator,
    );
  }

  int applyRoundHalfUp({
    required int amountMinor,
    required num multiplier,
  }) {
    final ratio = DecimalRatio.fromNum(multiplier, fieldName: 'multiplier');
    return _divideRoundHalfUp(
      BigInt.from(amountMinor) * ratio.numerator,
      ratio.denominator,
    );
  }

  int _divideCeil(BigInt numerator, BigInt denominator) {
    final quotient = numerator ~/ denominator;
    final remainder = numerator % denominator;
    if (remainder == BigInt.zero) {
      return quotient.toInt();
    }
    return (quotient + BigInt.one).toInt();
  }

  int _divideRoundHalfUp(BigInt numerator, BigInt denominator) {
    final quotient = numerator ~/ denominator;
    final remainder = numerator % denominator;
    if ((remainder * BigInt.from(2)) >= denominator) {
      return (quotient + BigInt.one).toInt();
    }
    return quotient.toInt();
  }
}
