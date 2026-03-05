import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/core/domain/value_objects/money.dart';
import 'package:local_transport/features/pricing/domain/entities/tariff.dart';
import 'package:local_transport/features/pricing/domain/entities/tariff_penalty_fees.dart';
import 'package:local_transport/features/pricing/domain/usecases/estimate_trip_price_breakdown.dart';
import 'package:local_transport/features/pricing/domain/usecases/resolve_tariff_multiplier.dart';

void main() {
  const useCase = EstimateTripPriceBreakdown();

  group('EstimateTripPriceBreakdown', () {
    test('calculates total with multiplier 1.0', () {
      final breakdown = useCase(
        tariff: _tariff(baseMinor: 100, perKmMinor: 200, perMinuteMinor: 10),
        distanceMeters: 2500,
        durationMinutes: 6,
        distanceKm: 2.5,
        multiplierSelection: const TariffMultiplierSelection(
          id: null,
          multiplier: 1,
        ),
      );

      expect(breakdown.baseMinor, 100);
      expect(breakdown.distanceMinor, 500);
      expect(breakdown.timeMinor, 60);
      expect(breakdown.subtotalMinor, 660);
      expect(breakdown.multiplierChargeMinor, 0);
      expect(breakdown.totalMinor, 660);
      expect(breakdown.multiplierId, isNull);
    });

    test('applies ceil rounding only at total level', () {
      final breakdown = useCase(
        tariff: _tariff(baseMinor: 123, perKmMinor: 107, perMinuteMinor: 9),
        distanceMeters: 1500,
        durationMinutes: 5,
        distanceKm: 1.5,
        multiplierSelection: const TariffMultiplierSelection(
          id: 'time_1',
          multiplier: 1.2,
        ),
      );

      expect(breakdown.subtotalMinor, 329);
      expect(breakdown.totalMinor, 395);
      expect(breakdown.multiplierChargeMinor, 66);
      expect(breakdown.subtotalMinor + breakdown.multiplierChargeMinor, 395);
      expect(breakdown.multiplierId, 'time_1');
    });

    test('normalizes negative distance and duration to zero', () {
      final breakdown = useCase(
        tariff: _tariff(baseMinor: 100, perKmMinor: 300, perMinuteMinor: 20),
        distanceMeters: -10,
        durationMinutes: -5,
        distanceKm: -2,
        multiplierSelection: const TariffMultiplierSelection(
          id: null,
          multiplier: 1.5,
        ),
      );

      expect(breakdown.distanceMinor, 0);
      expect(breakdown.timeMinor, 0);
      expect(breakdown.distanceKm, 0);
      expect(breakdown.durationMinutes, 0);
      expect(breakdown.subtotalMinor, 100);
      expect(breakdown.totalMinor, 150);
      expect(breakdown.multiplierChargeMinor, 50);
    });
  });
}

Tariff _tariff({
  required int baseMinor,
  required int perKmMinor,
  required int perMinuteMinor,
}) {
  return Tariff(
    id: 'tariff_test',
    base: Money(amountMinor: baseMinor, currency: CurrencyCode.eur),
    perKm: Money(amountMinor: perKmMinor, currency: CurrencyCode.eur),
    perMinute: Money(amountMinor: perMinuteMinor, currency: CurrencyCode.eur),
    extensionPerMinute: Money(
      amountMinor: perMinuteMinor,
      currency: CurrencyCode.eur,
    ),
    perWaitMinute: const Money(amountMinor: 0, currency: CurrencyCode.eur),
    penaltyFees: const TariffPenaltyFees.empty(),
  );
}
