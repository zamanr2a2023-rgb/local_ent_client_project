import '../../../tariffs/domain/entities/tariff_config.dart';
import '../../../trips/domain/entities/trip.dart';

class FareEngine {
  const FareEngine();

  int computeFareCents({
    required Trip trip,
    required TariffConfig tariffConfig,
  }) {
    final distanceKm = trip.tripDistanceMeters / 1000;
    final durationMinutes = (trip.tripDurationSeconds / 60).ceil();
    final waitingMinutes =
        trip.waitingMinutes + trip.extensionWaitingMinutes;

    final distanceCost = (distanceKm * tariffConfig.perKilometerCents).round();
    final durationCost = durationMinutes * tariffConfig.perMinuteCents;
    final waitingCost = waitingMinutes * tariffConfig.waitingPerMinuteCents;
    final penaltyCost = waitingMinutes > 0 ? tariffConfig.penaltyCents : 0;
    final multiplier = trip.fareMultiplier ?? 1.0;

    final subtotal =
        tariffConfig.baseFareCents + distanceCost + durationCost + waitingCost;
    final total = ((subtotal * multiplier).round()) + penaltyCost;

    return total < tariffConfig.minimumFareCents
        ? tariffConfig.minimumFareCents
        : total;
  }
}
