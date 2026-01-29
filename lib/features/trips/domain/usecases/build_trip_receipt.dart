import 'dart:developer' as developer;

import '../entities/trip.dart';
import '../entities/trip_receipt.dart';
import '../entities/trip_surcharge_status.dart';

class BuildTripReceipt {
  const BuildTripReceipt();

  TripReceipt call(Trip trip) {
    final storedReceipt = trip.receipt;
    if (storedReceipt != null) {
      return storedReceipt;
    }
    final pricing = trip.pricingSnapshot;
    final metering = trip.meteringSnapshot;
    final totalDistanceKm = metering?.totalDistanceKm ?? 0;
    final totalMinutes = metering?.totalMinutes ?? 0;
    final totalWaitMinutes = metering?.totalWaitMinutes ?? 0;
    final baseCents = pricing.baseCents;
    final distanceChargeCents =
        (pricing.perKmCents * totalDistanceKm).round();
    final timeChargeCents = pricing.perMinCents * totalMinutes;
    final waitChargeCents = pricing.perWaitMinCents * totalWaitMinutes;
    final penaltiesCents = trip.cancellationInfo?.feeCents ?? 0;
    final surchargeCents =
        trip.surchargeRequest.status == TripSurchargeStatus.approved
            ? trip.surchargeRequest.amountCents
            : 0;
    final baseSubtotalCents = baseCents +
        distanceChargeCents +
        timeChargeCents +
        waitChargeCents +
        penaltiesCents;
    final multiplier = _resolveMultiplier(trip);
    final subtotalCents = (baseSubtotalCents * multiplier).round();
    final discountCents = 0;
    final totalCents = subtotalCents - discountCents + surchargeCents;
    final multiplierChargeCents = subtotalCents - baseSubtotalCents;

    if (metering?.estimatedCostCents != null &&
        metering!.estimatedCostCents != totalCents) {
      developer.log(
        'Totais divergentes para a viagem ${trip.id}. '
        'Recebido ${metering.estimatedCostCents} vs calculado $totalCents.',
        name: 'BuildTripReceipt',
      );
    }

    return TripReceipt(
      baseCents: baseCents,
      distanceChargeCents: distanceChargeCents,
      timeChargeCents: timeChargeCents,
      waitChargeCents: waitChargeCents,
      penaltiesCents: penaltiesCents,
      surchargeCents: surchargeCents,
      subtotalCents: subtotalCents,
      discountCents: discountCents,
      multiplier: multiplier,
      multiplierChargeCents: multiplierChargeCents,
      totalCents: totalCents,
      totalDistanceKm: totalDistanceKm,
      totalMinutes: totalMinutes,
      totalWaitMinutes: totalWaitMinutes,
      hasMeteringData: metering != null,
    );
  }

  double _resolveMultiplier(Trip trip) {
    final pricing = trip.pricingSnapshot;
    if (pricing.appliedMultiplierId != null ||
        pricing.appliedMultiplier != 1.0) {
      return pricing.appliedMultiplier;
    }
    final activeMultiplierId = trip.meteringSnapshot?.activeMultiplierId;
    if (activeMultiplierId == null) {
      return 1.0;
    }
    return pricing.multipliers[activeMultiplierId] ?? 1.0;
  }
}
