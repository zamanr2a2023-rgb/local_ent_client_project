import '../entities/tariff.dart';
import '../entities/trip_price_breakdown.dart';
import 'calculate_distance_tier_charge.dart';
import 'resolve_tariff_multiplier.dart';

class EstimateTripPriceBreakdown {
  const EstimateTripPriceBreakdown({
    CalculateDistanceTierCharge calculateDistanceTierCharge =
        const CalculateDistanceTierCharge(),
  }) : _calculateDistanceTierCharge = calculateDistanceTierCharge;

  final CalculateDistanceTierCharge _calculateDistanceTierCharge;

  TripPriceBreakdown call({
    required Tariff tariff,
    required int distanceMeters,
    required int durationMinutes,
    required double distanceKm,
    required TariffMultiplierSelection multiplierSelection,
  }) {
    final normalizedDistanceMeters = distanceMeters < 0 ? 0 : distanceMeters;
    final normalizedDurationMinutes = durationMinutes < 0 ? 0 : durationMinutes;
    final normalizedDistanceKm = distanceKm < 0 ? 0.0 : distanceKm;

    final baseMinor = tariff.base.amountMinor;
    final distanceMinor = _calculateDistanceTierCharge(
      totalMeters: normalizedDistanceMeters,
      tiers: tariff.resolvedDistanceTiers,
    );
    final timeMinor = tariff.perMinute.amountMinor * normalizedDurationMinutes;
    final subtotalMinor = baseMinor + distanceMinor + timeMinor;
    final totalMinor = (subtotalMinor * multiplierSelection.multiplier).ceil();
    final multiplierChargeMinor = totalMinor - subtotalMinor;

    return TripPriceBreakdown(
      baseMinor: baseMinor,
      distanceMinor: distanceMinor,
      timeMinor: timeMinor,
      subtotalMinor: subtotalMinor,
      multiplier: multiplierSelection.multiplier,
      multiplierId: multiplierSelection.id,
      multiplierChargeMinor: multiplierChargeMinor,
      totalMinor: totalMinor,
      distanceKm: normalizedDistanceKm,
      durationMinutes: normalizedDurationMinutes,
    );
  }
}
