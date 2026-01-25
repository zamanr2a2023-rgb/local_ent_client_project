import 'trip_discount_breakdown.dart';

class TripReceipt {
  final int baseCents;
  final int distanceChargeCents;
  final int timeChargeCents;
  final int waitChargeCents;
  final int penaltiesCents;
  final int surchargeCents;
  final int subtotalCents;
  final int discountCents;
  final double multiplier;
  final int multiplierChargeCents;
  final int totalCents;
  final double totalDistanceKm;
  final int totalMinutes;
  final int totalWaitMinutes;
  final bool hasMeteringData;
  final TripDiscountBreakdown? discountBreakdown;

  const TripReceipt({
    required this.baseCents,
    required this.distanceChargeCents,
    required this.timeChargeCents,
    required this.waitChargeCents,
    required this.penaltiesCents,
    required this.surchargeCents,
    required this.subtotalCents,
    required this.discountCents,
    required this.multiplier,
    required this.multiplierChargeCents,
    required this.totalCents,
    required this.totalDistanceKm,
    required this.totalMinutes,
    required this.totalWaitMinutes,
    required this.hasMeteringData,
    this.discountBreakdown,
  });
}
