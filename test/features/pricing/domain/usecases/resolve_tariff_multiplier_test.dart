import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/features/pricing/domain/entities/tariff_multiplier_rule.dart';
import 'package:local_transport/features/pricing/domain/usecases/resolve_tariff_multiplier.dart';

void main() {
  const useCase = ResolveTariffMultiplier();

  group('ResolveTariffMultiplier', () {
    test('applies holiday before time range', () {
      final result = useCase(
        rules: [
          TariffMultiplierRule(
            id: 'time_range_0800_1000',
            type: TariffMultiplierType.timeRange,
            multiplier: 1.2,
            timeRange: const TariffTimeRange(
              startMinutes: 8 * 60,
              endMinutes: 10 * 60,
            ),
          ),
          TariffMultiplierRule(
            id: 'holiday',
            type: TariffMultiplierType.holiday,
            multiplier: 1.5,
            holidayDates: [DateTime(2026, 12, 25)],
          ),
        ],
        tripStart: DateTime(2026, 12, 25, 8, 30),
        transportMultiplier: 1.1,
      );

      expect(result.id, 'holiday');
      expect(result.multiplier, closeTo(1.65, 0.000001));
    });

    test('applies time range when no holiday matches', () {
      final result = useCase(
        rules: [
          TariffMultiplierRule(
            id: 'time_range_0800_1000',
            type: TariffMultiplierType.timeRange,
            multiplier: 1.2,
            timeRange: const TariffTimeRange(
              startMinutes: 8 * 60,
              endMinutes: 10 * 60,
            ),
          ),
        ],
        tripStart: DateTime(2026, 3, 20, 8, 30),
        transportMultiplier: 1.1,
      );

      expect(result.id, 'time_range_0800_1000');
      expect(result.multiplier, closeTo(1.32, 0.000001));
    });

    test('falls back to transport multiplier when no rule matches', () {
      final result = useCase(
        rules: [
          TariffMultiplierRule(
            id: 'holiday',
            type: TariffMultiplierType.holiday,
            multiplier: 1.5,
            holidayDates: [DateTime(2026, 12, 25)],
          ),
        ],
        tripStart: DateTime(2026, 3, 20, 8, 30),
        transportMultiplier: 1.1,
      );

      expect(result.id, isNull);
      expect(result.multiplier, closeTo(1.1, 0.000001));
    });
  });
}
