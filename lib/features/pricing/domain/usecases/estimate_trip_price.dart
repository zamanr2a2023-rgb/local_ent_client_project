import '../entities/tariff.dart';

class EstimateTripPrice {
  const EstimateTripPrice();

  int call({
    required Tariff tariff,
    required double distanceKm,
    required int durationMinutes,
    required String transportTypeId,
  }) {
    final base = tariff.baseCents;
    final perKm = tariff.perKmCents * distanceKm;
    final perMin = tariff.perMinCents * durationMinutes;
    final subtotal = base + perKm + perMin;
    final multiplier = tariff.multipliers[transportTypeId] ?? 1;
    return (subtotal * multiplier).ceil();
  }
}
