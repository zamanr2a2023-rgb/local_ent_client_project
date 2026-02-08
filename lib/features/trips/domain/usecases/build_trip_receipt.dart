import 'dart:developer' as developer;
import 'dart:math' as math;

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
    final metering = _resolveMetering(trip);
    final totalDistanceKm = metering.totalDistanceKm;
    final totalMinutes = metering.totalMinutes;
    final totalWaitMinutes = metering.totalWaitMinutes;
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
    final rawSubtotalCents = (baseSubtotalCents * multiplier).round();
    final subtotalCents = !metering.hasMeteringData &&
            pricing.estimatedTotalCents != null
        ? math.max(rawSubtotalCents, pricing.estimatedTotalCents!)
        : rawSubtotalCents;
    final discountCents = 0;
    final totalCents = subtotalCents - discountCents + surchargeCents;
    final multiplierChargeCents = subtotalCents - baseSubtotalCents;

    if (trip.meteringSnapshot?.estimatedCostCents != null &&
        trip.meteringSnapshot!.estimatedCostCents != totalCents) {
      developer.log(
        'Totais divergentes para a viagem ${trip.id}. '
        'Recebido ${trip.meteringSnapshot!.estimatedCostCents} '
        'vs calculado $totalCents.',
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
    return 1.0;
  }

  _ResolvedMetering _resolveMetering(Trip trip) {
    final snapshot = trip.meteringSnapshot;
    final hasSnapshotData = snapshot != null &&
        (snapshot.totalMinutes > 0 ||
            snapshot.totalWaitMinutes > 0 ||
            snapshot.totalDistanceKm > 0);
    if (hasSnapshotData) {
      return _ResolvedMetering(
        totalDistanceKm: snapshot!.totalDistanceKm,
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
