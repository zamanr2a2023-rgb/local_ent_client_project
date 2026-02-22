import '../entities/tariff_distance_tier.dart';

class CalculateDistanceTierCharge {
  const CalculateDistanceTierCharge();

  int call({
    required int totalMeters,
    required List<TariffDistanceTier> tiers,
  }) {
    if (totalMeters <= 0 || tiers.isEmpty) {
      return 0;
    }
    final normalizedMeters = totalMeters < 0 ? 0 : totalMeters;
    var chargeMinor = 0;
    for (final tier in tiers) {
      final tierStart = tier.startMetersInclusive;
      final tierEnd = tier.endMetersExclusive ?? normalizedMeters;
      final coveredMeters = _resolveCoveredMeters(
        totalMeters: normalizedMeters,
        tierStart: tierStart,
        tierEnd: tierEnd,
      );
      if (coveredMeters <= 0) {
        continue;
      }
      final numerator = coveredMeters * tier.perKm.amountMinor;
      chargeMinor += _roundHalfUp(numerator: numerator, denominator: 1000);
    }
    return chargeMinor;
  }

  int _resolveCoveredMeters({
    required int totalMeters,
    required int tierStart,
    required int tierEnd,
  }) {
    if (totalMeters <= tierStart || tierEnd <= tierStart) {
      return 0;
    }
    final effectiveEnd = totalMeters < tierEnd ? totalMeters : tierEnd;
    return effectiveEnd - tierStart;
  }

  int _roundHalfUp({required int numerator, required int denominator}) {
    return (numerator + (denominator ~/ 2)) ~/ denominator;
  }
}
