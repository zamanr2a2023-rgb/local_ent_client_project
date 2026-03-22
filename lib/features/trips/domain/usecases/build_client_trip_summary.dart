import 'dart:developer' as developer;

import '../entities/client_trip_overview.dart';
import '../entities/client_trip_status.dart';
import '../entities/trip.dart';
import '../entities/trip_cancellation_info.dart';
import '../entities/trip_state.dart';

class BuildClientTripSummary {
  const BuildClientTripSummary();

  ClientTripListItem? call(Trip trip) {
    final status = _statusFromState(trip.state);
    if (status == null) {
      return null;
    }
    return ClientTripListItem(
      trip: trip,
      status: status,
      date: _resolveDate(trip),
      finalCostMinor: _resolveFinalCost(trip),
    );
  }

  ClientTripStatus? _statusFromState(TripState state) {
    switch (state) {
      case TripState.requested:
      case TripState.driverAssignedWaitingAcceptance:
      case TripState.driverAccepted:
      case TripState.driverDeclined:
      case TripState.driverEnRoute:
      case TripState.driverArrived:
        return ClientTripStatus.upcoming;
      case TripState.inTrip:
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
        return ClientTripStatus.current;
      case TripState.completed:
      case TripState.chargeApplied:
      case TripState.noDriversAvailable:
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
        return ClientTripStatus.completed;
    }
  }

  DateTime? _resolveDate(Trip trip) {
    return trip.timestamps.requestedAt ??
        trip.timestamps.createdAt ??
        trip.timestamps.startedAt ??
        trip.timestamps.completedAt ??
        trip.timestamps.updatedAt;
  }

  int? _resolveFinalCost(Trip trip) {
    if (trip.packageCoverage?.isIncludedFare ?? false) {
      return null;
    }
    final cancellation = trip.cancellationInfo;
    if (_isChargeApplied(trip.state, cancellation)) {
      return cancellation?.feeMinor;
    }
    if (trip.state == TripState.completed ||
        trip.state == TripState.chargeApplied) {
      final receiptTotalMinor = trip.receipt?.totalMinor;
      if (receiptTotalMinor != null) {
        return receiptTotalMinor;
      }
      final meteringEstimateMinor = trip.meteringSnapshot?.estimatedCostMinor;
      if (_isMeaningfulCost(meteringEstimateMinor)) {
        return meteringEstimateMinor;
      }
      final pricingEstimateMinor = trip.pricingSnapshot.estimatedTotalMinor;
      if (_isMeaningfulCost(pricingEstimateMinor)) {
        return pricingEstimateMinor;
      }
      developer.log(
        'Viagem concluída sem recibo ou estimativas de custo: ${trip.id}.',
        name: 'BuildClientTripSummary',
        level: 1000,
      );
    }
    return null;
  }

  bool _isChargeApplied(TripState state, TripCancellationInfo? cancellation) {
    return cancellation != null &&
        cancellation.feeMinor > 0 &&
        (state == TripState.completed ||
            state == TripState.chargeApplied ||
            state == TripState.cancelledByClient ||
            state == TripState.cancelledByDriver ||
            state == TripState.noShow);
  }

  bool _isMeaningfulCost(int? value) {
    return value != null && value > 0;
  }
}
