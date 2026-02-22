import '../../../../core/domain/value_objects/money.dart';
import '../../../pricing/domain/entities/tariff_distance_tier.dart';

class TripPricingSnapshot {
  final Money base;
  final Money perKm;
  final Money perMinute;
  final Money perWaitMinute;
  final Money extensionPerMinute;
  final List<TariffDistanceTier> distanceTiers;
  final Money lateCancellationFee;
  final Money noShowFee;
  final String? appliedMultiplierId;
  final double appliedMultiplier;
  final String? tariffId;
  final DateTime? tariffUpdatedAt;
  final String? pricingScheduleId;
  final String? specialDayId;
  final Map<String, double> multipliers;
  final Money? estimatedTotal;

  const TripPricingSnapshot({
    required this.base,
    required this.perKm,
    required this.perMinute,
    required this.perWaitMinute,
    required this.extensionPerMinute,
    this.distanceTiers = const [],
    required this.lateCancellationFee,
    required this.noShowFee,
    this.appliedMultiplierId,
    this.appliedMultiplier = 1,
    this.tariffId,
    this.tariffUpdatedAt,
    this.pricingScheduleId,
    this.specialDayId,
    this.multipliers = const {},
    this.estimatedTotal,
  });

  int get baseMinor => base.amountMinor;
  int get perKmMinor => perKm.amountMinor;
  int get perMinuteMinor => perMinute.amountMinor;
  int get perWaitMinuteMinor => perWaitMinute.amountMinor;
  int get extensionPerMinuteMinor => extensionPerMinute.amountMinor;
  int get lateCancellationFeeMinor => lateCancellationFee.amountMinor;
  int get noShowFeeMinor => noShowFee.amountMinor;
  int? get estimatedTotalMinor => estimatedTotal?.amountMinor;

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
}
