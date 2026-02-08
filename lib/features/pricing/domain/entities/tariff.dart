import '../../../../core/domain/value_objects/money.dart';
import 'tariff_multiplier_rule.dart';
import 'tariff_penalty_fees.dart';

class Tariff {
  final String id;
  final Money base;
  final Money perKm;
  final Money perMinute;
  final Money perWaitMinute;
  final TariffPenaltyFees penaltyFees;
  final List<TariffMultiplierRule> multiplierRules;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  int get baseCents => base.amountMinor;

  int get perKmCents => perKm.amountMinor;

  int get perMinCents => perMinute.amountMinor;

  int get perWaitMinCents => perWaitMinute.amountMinor;

  const Tariff({
    required this.id,
    required this.base,
    required this.perKm,
    required this.perMinute,
    required this.perWaitMinute,
    this.penaltyFees = const TariffPenaltyFees.empty(),
    this.multiplierRules = const [],
    this.createdAt,
    this.updatedAt,
  });
}
