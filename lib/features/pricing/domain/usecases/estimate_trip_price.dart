import '../entities/tariff.dart';
import '../services/pricing_multiplier_math.dart';
import 'calculate_distance_tier_charge.dart';
import 'resolve_tariff_multiplier.dart';

class EstimateTripPrice {
  const EstimateTripPrice({
    CalculateDistanceTierCharge calculateDistanceTierCharge =
        const CalculateDistanceTierCharge(),
    PricingMultiplierMath pricingMultiplierMath = const PricingMultiplierMath(),
  }) : _calculateDistanceTierCharge = calculateDistanceTierCharge,
       _pricingMultiplierMath = pricingMultiplierMath;

  final CalculateDistanceTierCharge _calculateDistanceTierCharge;
  final PricingMultiplierMath _pricingMultiplierMath;

  int call({
    required Tariff tariff,
    required String transportTypeId,
    required int distanceMeters,
    required int durationMinutes,
    required TariffMultiplierSelection multiplierSelection,
  }) {
    final base = tariff.baseForTransportType(transportTypeId).amountMinor;
    final distanceMinor = _calculateDistanceTierCharge(
      totalMeters: distanceMeters,
      tiers: tariff.resolvedDistanceTiers,
    );
    final subtotal = base + distanceMinor;
    return _pricingMultiplierMath.applyCeil(
      amountMinor: subtotal,
      multiplier: multiplierSelection.multiplier,
    );
  }
}
