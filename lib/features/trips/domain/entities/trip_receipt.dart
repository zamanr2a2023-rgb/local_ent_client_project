import 'trip_discount_breakdown.dart';

class TripReceipt {
  final int baseMinor;
  final int distanceChargeMinor;
  final int timeChargeMinor;
  final int waitChargeMinor;
  final int penaltiesMinor;
  final int surchargeMinor;
  final int subtotalMinor;
  final int discountMinor;
  final double multiplier;
  final int multiplierChargeMinor;
  final int totalMinor;
  final double totalDistanceKm;
  final int totalMinutes;
  final int totalWaitMinutes;
  final bool hasMeteringData;
  final TripDiscountBreakdown? discountBreakdown;

  const TripReceipt({
    required this.baseMinor,
    required this.distanceChargeMinor,
    required this.timeChargeMinor,
    required this.waitChargeMinor,
    required this.penaltiesMinor,
    required this.surchargeMinor,
    required this.subtotalMinor,
    required this.discountMinor,
    required this.multiplier,
    required this.multiplierChargeMinor,
    required this.totalMinor,
    required this.totalDistanceKm,
    required this.totalMinutes,
    required this.totalWaitMinutes,
    required this.hasMeteringData,
    this.discountBreakdown,
  });
}
