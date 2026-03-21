import 'dart:developer' as developer;
import 'dart:math' as math;

import '../../../pricing/domain/usecases/calculate_distance_tier_charge.dart';
import '../../../pricing/domain/services/pricing_multiplier_math.dart';
import '../entities/trip.dart';
import '../entities/trip_receipt.dart';
import '../entities/trip_surcharge_status.dart';

class BuildTripReceipt {
  const BuildTripReceipt({
    CalculateDistanceTierCharge calculateDistanceTierCharge =
        const CalculateDistanceTierCharge(),
    PricingMultiplierMath pricingMultiplierMath = const PricingMultiplierMath(),
  }) : _calculateDistanceTierCharge = calculateDistanceTierCharge,
       _pricingMultiplierMath = pricingMultiplierMath;

  final CalculateDistanceTierCharge _calculateDistanceTierCharge;
  final PricingMultiplierMath _pricingMultiplierMath;

  TripReceipt call(Trip trip) {
    final storedReceipt = trip.receipt;
    if (storedReceipt != null) {
      return storedReceipt;
    }
    final pricing = trip.pricingSnapshot;
    final metering = _resolveMetering(trip);
    final totalDistanceKm = metering.totalDistanceKm;
    final totalMinutes = metering.totalMinutes;
    final totalWaitMinutes = metering.totalWaitMinutes;
    final baseMinor = pricing.baseMinor;
    final distanceChargeMinor = _calculateDistanceTierCharge(
      totalMeters: (totalDistanceKm * 1000).round(),
      tiers: pricing.resolvedDistanceTiers,
    );
    final waitChargeMinor = pricing.perWaitMinuteMinor * totalWaitMinutes;
    final penaltiesMinor = trip.cancellationInfo?.feeMinor ?? 0;
    final surchargeMinor =
        trip.surchargeRequest.status == TripSurchargeStatus.approved
        ? trip.surchargeRequest.amountMinor
        : 0;
    final preMultiplierSubtotalMinor =
        baseMinor + distanceChargeMinor + waitChargeMinor;
    final multiplier = _resolveMultiplier(trip);
    final rawSubtotalMinor = _pricingMultiplierMath.applyRoundHalfUp(
      amountMinor: preMultiplierSubtotalMinor,
      multiplier: multiplier,
    );
    final subtotalMinor =
        !metering.hasMeteringData && pricing.estimatedTotalMinor != null
        ? math.max(rawSubtotalMinor, pricing.estimatedTotalMinor!)
        : rawSubtotalMinor;
    final discountMinor = 0;
    final totalMinor =
        math.max(subtotalMinor - discountMinor, 0) +
        penaltiesMinor +
        surchargeMinor;
    final multiplierChargeMinor = subtotalMinor - preMultiplierSubtotalMinor;

    if (trip.meteringSnapshot?.estimatedCostMinor != null &&
        trip.meteringSnapshot!.estimatedCostMinor != totalMinor) {
      developer.log(
        'Totais divergentes para a viagem ${trip.id}. '
        'Recebido ${trip.meteringSnapshot!.estimatedCostMinor} '
        'vs calculado $totalMinor.',
        name: 'BuildTripReceipt',
      );
    }

    return TripReceipt(
      baseMinor: baseMinor,
      distanceChargeMinor: distanceChargeMinor,
      waitChargeMinor: waitChargeMinor,
      penaltiesMinor: penaltiesMinor,
      surchargeMinor: surchargeMinor,
      subtotalMinor: subtotalMinor,
      discountMinor: discountMinor,
      multiplier: multiplier,
      multiplierChargeMinor: multiplierChargeMinor,
      totalMinor: totalMinor,
      totalDistanceKm: totalDistanceKm,
      totalMinutes: totalMinutes,
      totalWaitMinutes: totalWaitMinutes,
      hasMeteringData: metering.hasMeteringData,
    );
  }

  double _resolveMultiplier(Trip trip) {
    final pricing = trip.pricingSnapshot;
    final activeMultiplierId = trip.meteringSnapshot?.activeMultiplierId;
    if (activeMultiplierId != null) {
      final mapped = pricing.multipliers[activeMultiplierId];
      if (mapped != null) {
        return mapped;
      }
    }
    if (pricing.appliedMultiplier > 0) {
      return pricing.appliedMultiplier;
    }
    return 1;
  }

  _ResolvedMetering _resolveMetering(Trip trip) {
    final snapshot = trip.meteringSnapshot;
    final hasSnapshotData =
        snapshot != null &&
        (snapshot.totalMinutes > 0 ||
            snapshot.totalWaitMinutes > 0 ||
            snapshot.totalDistanceKm > 0);
    if (hasSnapshotData) {
      return _ResolvedMetering(
        totalDistanceKm: snapshot.totalDistanceKm,
        totalMinutes: snapshot.totalMinutes,
        totalWaitMinutes: snapshot.totalWaitMinutes,
        hasMeteringData: true,
      );
    }
    final arrivedAt = trip.timestamps.arrivedAt;
    final startedAt = trip.timestamps.startedAt;
    final finishedAt =
        trip.timestamps.arrivedDestinationAt ?? trip.timestamps.completedAt;
    final waitMinutes = arrivedAt != null && startedAt != null
        ? math.max(0, startedAt.difference(arrivedAt).inMinutes)
        : 0;
    final tripMinutes = startedAt != null && finishedAt != null
        ? math.max(0, finishedAt.difference(startedAt).inMinutes)
        : 0;
    final hasFallback = waitMinutes > 0 || tripMinutes > 0;
    return _ResolvedMetering(
      totalDistanceKm: snapshot?.totalDistanceKm ?? 0,
      totalMinutes: hasFallback ? tripMinutes : 0,
      totalWaitMinutes: hasFallback ? waitMinutes : 0,
      hasMeteringData: hasFallback,
    );
  }
}

class _ResolvedMetering {
  final double totalDistanceKm;
  final int totalMinutes;
  final int totalWaitMinutes;
  final bool hasMeteringData;

  const _ResolvedMetering({
    required this.totalDistanceKm,
    required this.totalMinutes,
    required this.totalWaitMinutes,
    required this.hasMeteringData,
  });
}
