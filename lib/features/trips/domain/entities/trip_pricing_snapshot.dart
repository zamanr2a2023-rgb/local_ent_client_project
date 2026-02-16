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

  int get baseMinor => base.amountMinor;
  int get perKmMinor => perKm.amountMinor;
  int get perMinuteMinor => perMinute.amountMinor;
  int get perWaitMinuteMinor => perWaitMinute.amountMinor;
  int get lateCancellationFeeMinor => lateCancellationFee.amountMinor;
  int get noShowFeeMinor => noShowFee.amountMinor;
  int? get estimatedTotalMinor => estimatedTotal?.amountMinor;
}
