import '../entities/tariff.dart';
import 'resolve_tariff_multiplier.dart';

class EstimateTripPrice {
  const EstimateTripPrice();

  int call({
    required Tariff tariff,
    required double distanceKm,
    required int durationMinutes,
    required TariffMultiplierSelection multiplierSelection,
  }) {
    final base = tariff.base.amountMinor;
    final perKm = tariff.perKm.amountMinor * distanceKm;
    final perMin = tariff.perMinute.amountMinor * durationMinutes;
    final subtotal = base + perKm + perMin;
    final multiplier = multiplierSelection.multiplier;
    return (subtotal * multiplier).ceil();
  }
}
