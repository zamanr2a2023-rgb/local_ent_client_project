import '../entities/tariff.dart';
import 'calculate_distance_tier_charge.dart';
import 'resolve_tariff_multiplier.dart';

class EstimateTripPrice {
  const EstimateTripPrice({
    CalculateDistanceTierCharge calculateDistanceTierCharge =
        const CalculateDistanceTierCharge(),
  }) : _calculateDistanceTierCharge = calculateDistanceTierCharge;

  final CalculateDistanceTierCharge _calculateDistanceTierCharge;

  int call({
    required Tariff tariff,
    required int distanceMeters,
    required int durationMinutes,
    required TariffMultiplierSelection multiplierSelection,
  }) {
    final base = tariff.base.amountMinor;
    final distanceMinor = _calculateDistanceTierCharge(
      totalMeters: distanceMeters,
      tiers: tariff.resolvedDistanceTiers,
    );
    final perMin = tariff.perMinute.amountMinor * durationMinutes;
    final subtotal = base + distanceMinor + perMin;
    final multiplier = multiplierSelection.multiplier;
    return (subtotal * multiplier).ceil();
  }
}
