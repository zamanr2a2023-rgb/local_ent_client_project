import '../entities/tariff.dart';
import '../entities/trip_price_breakdown.dart';
import '../services/pricing_multiplier_math.dart';
import 'calculate_distance_tier_charge.dart';
import 'resolve_tariff_multiplier.dart';

class EstimateTripPriceBreakdown {
  const EstimateTripPriceBreakdown({
    CalculateDistanceTierCharge calculateDistanceTierCharge =
        const CalculateDistanceTierCharge(),
    PricingMultiplierMath pricingMultiplierMath = const PricingMultiplierMath(),
  }) : _calculateDistanceTierCharge = calculateDistanceTierCharge,
       _pricingMultiplierMath = pricingMultiplierMath;

  final CalculateDistanceTierCharge _calculateDistanceTierCharge;
  final PricingMultiplierMath _pricingMultiplierMath;

  TripPriceBreakdown call({
    required Tariff tariff,
    required String transportTypeId,
    required int distanceMeters,
    required int durationMinutes,
    required double distanceKm,
    required TariffMultiplierSelection multiplierSelection,
  }) {
    final normalizedDistanceMeters = distanceMeters < 0 ? 0 : distanceMeters;
    final normalizedDurationMinutes = durationMinutes < 0 ? 0 : durationMinutes;
    final normalizedDistanceKm = distanceKm < 0 ? 0.0 : distanceKm;

    final baseMinor = tariff.baseForTransportType(transportTypeId).amountMinor;
    final distanceMinor = _calculateDistanceTierCharge(
      totalMeters: normalizedDistanceMeters,
      tiers: tariff.resolvedDistanceTiers,
    );
    final subtotalMinor = baseMinor + distanceMinor;
    final totalMinor = _pricingMultiplierMath.applyCeil(
      amountMinor: subtotalMinor,
      multiplier: multiplierSelection.multiplier,
    );
    final multiplierChargeMinor = totalMinor - subtotalMinor;

    return TripPriceBreakdown(
      baseMinor: baseMinor,
      distanceMinor: distanceMinor,
      subtotalMinor: subtotalMinor,
      multiplier: multiplierSelection.multiplier,
      multiplierId: multiplierSelection.id,
      transportTypeId: multiplierSelection.transportTypeId,
      timeRangeRuleId: multiplierSelection.timeRangeRuleId,
      timeRangeMultiplier: multiplierSelection.timeRangeMultiplier,
      holidayRuleId: multiplierSelection.holidayRuleId,
      holidayMultiplier: multiplierSelection.holidayMultiplier,
      evaluationTimestamp: multiplierSelection.evaluationTimestamp,
      evaluationTimeZone: multiplierSelection.evaluationTimeZone,
      multiplierChargeMinor: multiplierChargeMinor,
      totalMinor: totalMinor,
      distanceKm: normalizedDistanceKm,
      durationMinutes: normalizedDurationMinutes,
    );
  }
}
