import 'dart:developer' as developer;

import '../../../../core/domain/value_objects/money.dart';
import '../../../pricing/domain/entities/tariff.dart';
import '../../../pricing/domain/usecases/resolve_tariff_multiplier.dart';
import '../../../trips/domain/entities/trip_location.dart';
import '../../../trips/domain/entities/trip_pricing_snapshot.dart';
import '../../../trips/domain/entities/trip_request.dart';
import '../../../trips/domain/entities/trip_transport_type.dart';
import '../entities/trip_draft.dart';

enum TripRequestBuildFailure {
  missingData,
}

class TripRequestBuildResult {
  final TripRequest? request;
  final TripRequestBuildFailure? failure;

  const TripRequestBuildResult._({this.request, this.failure});

  bool get isSuccess => request != null;

  const TripRequestBuildResult.success(TripRequest request)
    : this._(request: request);

  const TripRequestBuildResult.failure(TripRequestBuildFailure failure)
    : this._(failure: failure);
}

class BuildTripRequest {
  BuildTripRequest(this._resolveTariffMultiplier);

  final ResolveTariffMultiplier _resolveTariffMultiplier;

  TripRequestBuildResult call({
    required String? clientId,
    required TripDraft? draft,
    required Tariff? tariff,
    required int? estimatedTotalMinor,
    DateTime? tripStart,
  }) {
    if (clientId == null || clientId.isEmpty) {
      return const TripRequestBuildResult.failure(
        TripRequestBuildFailure.missingData,
      );
    }
    if (draft == null || tariff == null || estimatedTotalMinor == null) {
      return const TripRequestBuildResult.failure(
        TripRequestBuildFailure.missingData,
      );
    }
    final pickupLatitude = draft.pickupLatitude;
    final pickupLongitude = draft.pickupLongitude;
    final pickupAddress = draft.pickupAddress;
    if (pickupLatitude == null ||
        pickupLongitude == null ||
        pickupAddress == null ||
        pickupAddress.trim().isEmpty) {
      return const TripRequestBuildResult.failure(
        TripRequestBuildFailure.missingData,
      );
    }
    final destinationAddress = draft.destinationAddress;
    if (destinationAddress.trim().isEmpty) {
      return const TripRequestBuildResult.failure(
        TripRequestBuildFailure.missingData,
      );
    }
    final transportType = draft.transportType;
    if (transportType == null ||
        transportType.id.isEmpty ||
        transportType.name.isEmpty) {
      return const TripRequestBuildResult.failure(
        TripRequestBuildFailure.missingData,
      );
    }
    final multiplierSelection = _resolveTariffMultiplier(
      rules: tariff.multiplierRules,
      tripStart: tripStart ?? DateTime.now(),
      transportMultiplier: transportType.multiplier,
    );
    developer.log(
      'Multiplicador aplicado: '
      '${multiplierSelection.multiplier} (regra ${multiplierSelection.id}).',
      name: 'BuildTripRequest',
    );
    final request = TripRequest(
      clientId: clientId,
      pickup: TripLocation(
        latitude: pickupLatitude,
        longitude: pickupLongitude,
        address: pickupAddress,
      ),
      destination: TripLocation(
        latitude: draft.destinationLatitude,
        longitude: draft.destinationLongitude,
        address: destinationAddress,
      ),
      transportType: TripTransportType(
        id: transportType.id,
        name: transportType.name,
      ),
      pricingSnapshot: TripPricingSnapshot(
        base: tariff.base,
        perKm: tariff.perKm,
        perMinute: tariff.perMinute,
        perWaitMinute: tariff.perWaitMinute,
        extensionPerMinute: tariff.extensionPerMinute,
        distanceTiers: tariff.resolvedDistanceTiers,
        lateCancellationFee: tariff.penaltyFees.lateCancellation,
        noShowFee: tariff.penaltyFees.noShow,
        appliedMultiplierId: multiplierSelection.id,
        appliedMultiplier: multiplierSelection.multiplier,
        tariffId: tariff.id,
        tariffUpdatedAt: tariff.updatedAt,
        estimatedTotal: Money(
          amountMinor: estimatedTotalMinor,
          currency: tariff.base.currency,
        ),
      ),
    );
    return TripRequestBuildResult.success(request);
  }
}
