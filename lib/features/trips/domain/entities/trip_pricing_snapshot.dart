import '../../../../core/domain/value_objects/money.dart';
import '../../../pricing/domain/entities/tariff_distance_tier.dart';

class TripPricingSnapshot {
  static const latestPricingSchemaVersion = 3;

  final Money base;
  final Money perKm;
  final Money perWaitMinute;
  final List<TariffDistanceTier> distanceTiers;
  final Money lateCancellationFee;
  final Money noShowFee;
  final String? appliedMultiplierId;
  final double appliedMultiplier;
  final int? pricingSchemaVersion;
  final String? tariffId;
  final DateTime? tariffUpdatedAt;
  final String? resolvedBaseTransportTypeId;
  final String? resolvedBaseSource;
  final String? pricingScheduleId;
  final String? specialDayId;
  final double? transportMultiplier;
  final double? timeRangeMultiplier;
  final double? holidayMultiplier;
  final DateTime? evaluationTimestamp;
  final String? evaluationTimeZone;
  final Map<String, double> multipliers;
  final Money? estimatedTotal;

  const TripPricingSnapshot({
    required this.base,
    required this.perKm,
    required this.perWaitMinute,
    this.distanceTiers = const [],
    required this.lateCancellationFee,
    required this.noShowFee,
    this.appliedMultiplierId,
    this.appliedMultiplier = 1,
    this.pricingSchemaVersion,
    this.tariffId,
    this.tariffUpdatedAt,
    this.resolvedBaseTransportTypeId,
    this.resolvedBaseSource,
    this.pricingScheduleId,
    this.specialDayId,
    this.transportMultiplier,
    this.timeRangeMultiplier,
    this.holidayMultiplier,
    this.evaluationTimestamp,
    this.evaluationTimeZone,
    this.multipliers = const {},
    this.estimatedTotal,
  });

  int get baseMinor => base.amountMinor;
  int get perKmMinor => perKm.amountMinor;
  int get perWaitMinuteMinor => perWaitMinute.amountMinor;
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
