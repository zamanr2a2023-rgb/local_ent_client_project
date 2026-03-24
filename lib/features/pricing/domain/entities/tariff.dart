import '../../../../core/domain/value_objects/money.dart';
import 'tariff_distance_tier.dart';
import 'tariff_multiplier_rule.dart';
import 'tariff_penalty_fees.dart';

class Tariff {
  final String id;
  final Map<String, Money> baseByTransportType;
  final Money perKm;
  final Money perWaitMinute;
  final List<TariffDistanceTier> distanceTiers;
  final TariffPenaltyFees penaltyFees;
  final List<TariffMultiplierRule> multiplierRules;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  int get perKmMinor => perKm.amountMinor;

  int get perWaitMinuteMinor => perWaitMinute.amountMinor;

  Map<String, Money> get normalizedBaseByTransportType {
    final entries = baseByTransportType.entries.toList(growable: false)
      ..sort((left, right) => left.key.compareTo(right.key));
    return Map<String, Money>.fromEntries(entries);
  }

  Money baseForTransportType(String transportTypeId) {
    final normalizedTransportTypeId = transportTypeId.trim();
    final baseFare = baseByTransportType[normalizedTransportTypeId];
    if (baseFare != null) {
      return baseFare;
    }
    throw StateError(
      'Tariff $id missing base fare for transport type '
      '$normalizedTransportTypeId.',
    );
  }

  List<TariffDistanceTier> get resolvedDistanceTiers {
    if (distanceTiers.isNotEmpty) {
      return distanceTiers;
    }
    return [
      TariffDistanceTier(
        startMetersInclusive: 0,
        endMetersExclusive: null,
        perKm: perKm,
      ),
    ];
  }

  const Tariff({
    required this.id,
    required this.baseByTransportType,
    required this.perKm,
    required this.perWaitMinute,
    this.distanceTiers = const [],
    this.penaltyFees = const TariffPenaltyFees.empty(),
    this.multiplierRules = const [],
    this.createdAt,
    this.updatedAt,
  });
}
