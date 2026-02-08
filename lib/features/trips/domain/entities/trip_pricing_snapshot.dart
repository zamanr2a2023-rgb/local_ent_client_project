import '../../../../core/domain/value_objects/money.dart';

class TripPricingSnapshot {
  final Money base;
  final Money perKm;
  final Money perMinute;
  final Money perWaitMinute;
  final Money lateCancellationFee;
  final Money noShowFee;
  final String? appliedMultiplierId;
  final double appliedMultiplier;
  final String? pricingScheduleId;
  final String? specialDayId;
  final Map<String, double> multipliers;
  final Money? estimatedTotal;

  const TripPricingSnapshot({
    required this.base,
    required this.perKm,
    required this.perMinute,
    required this.perWaitMinute,
    required this.lateCancellationFee,
    required this.noShowFee,
    this.appliedMultiplierId,
    this.appliedMultiplier = 1,
    this.pricingScheduleId,
    this.specialDayId,
    this.multipliers = const {},
    this.estimatedTotal,
  });

  int get baseCents => base.amountMinor;
  int get perKmCents => perKm.amountMinor;
  int get perMinCents => perMinute.amountMinor;
  int get perWaitMinCents => perWaitMinute.amountMinor;
  int get lateCancellationFeeCents => lateCancellationFee.amountMinor;
  int get noShowFeeCents => noShowFee.amountMinor;
  int? get estimatedTotalCents => estimatedTotal?.amountMinor;
}
