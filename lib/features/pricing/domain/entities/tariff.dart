import 'tariff_multiplier_rule.dart';
import 'tariff_penalty_fees.dart';

class Tariff {
  final String id;
  final int baseCents;
  final int perKmCents;
  final int perMinCents;
  final int perWaitMinCents;
  final TariffPenaltyFees penaltyFees;
  final List<TariffMultiplierRule> multiplierRules;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Tariff({
    required this.id,
    required this.baseCents,
    required this.perKmCents,
    required this.perMinCents,
    required this.perWaitMinCents,
    this.penaltyFees = const TariffPenaltyFees.empty(),
    this.multiplierRules = const [],
    this.createdAt,
    this.updatedAt,
  });
}
