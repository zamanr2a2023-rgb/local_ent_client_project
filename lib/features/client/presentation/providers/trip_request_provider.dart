import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../pricing/domain/entities/tariff.dart';
import '../../../pricing/domain/usecases/resolve_tariff_multiplier.dart';
import '../../../trips/domain/entities/trip_location.dart';
import '../../../trips/domain/entities/trip_pricing_snapshot.dart';
import '../../../trips/domain/entities/trip_request.dart';
import '../../../trips/domain/entities/trip_transport_type.dart';
import '../../../trips/domain/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/check_driver_availability.dart';
import '../../../trips/domain/usecases/request_trip.dart';
import '../../../auth/domain/providers/auth_domain_providers.dart';
import '../../../pricing/domain/providers/pricing_domain_providers.dart';
import '../../domain/providers/client_domain_providers.dart';
import '../../domain/entities/trip_draft.dart';
import '../../domain/usecases/validate_trip_eligibility.dart';
import '../../../trips/domain/entities/trip.dart';

enum TripRequestFailure {
  missingData,
  insufficientFunds,
  noDrivers,
  requestFailed,
}

class TripRequestState {
  final bool isSubmitting;
  final Trip? trip;
  final TripRequestFailure? failure;

  const TripRequestState({this.isSubmitting = false, this.trip, this.failure});

  TripRequestState copyWith({
    bool? isSubmitting,
    Trip? trip,
    TripRequestFailure? failure,
  }) {
    return TripRequestState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      trip: trip ?? this.trip,
      failure: failure,
    );
  }
}

class TripRequestController extends StateNotifier<TripRequestState> {
  TripRequestController({
    required RequestTrip requestTrip,
    required GetCurrentUserId getCurrentUserId,
    required ResolveTariffMultiplier resolveTariffMultiplier,
    required ValidateTripEligibility validateTripEligibility,
    required CheckDriverAvailability checkDriverAvailability,
  }) : _requestTrip = requestTrip,
       _getCurrentUserId = getCurrentUserId,
       _resolveTariffMultiplier = resolveTariffMultiplier,
       _validateTripEligibility = validateTripEligibility,
       _checkDriverAvailability = checkDriverAvailability,
       super(const TripRequestState());

  final RequestTrip _requestTrip;
  final GetCurrentUserId _getCurrentUserId;
  final ResolveTariffMultiplier _resolveTariffMultiplier;
  final ValidateTripEligibility _validateTripEligibility;
  final CheckDriverAvailability _checkDriverAvailability;

  Future<void> submit({
    required TripDraft? draft,
    required Tariff? tariff,
    required int? estimatedTotalCents,
  }) async {
    if (state.isSubmitting) {
      developer.log(
        'Pedido de viagem já em curso, a ignorar duplicado.',
        name: 'TripRequestController',
      );
      return;
    }
    if (state.trip != null) {
      developer.log(
        'Viagem já criada, a ignorar novo pedido.',
        name: 'TripRequestController',
      );
      return;
    }
    final clientId = _getCurrentUserId();
    if (clientId == null || clientId.isEmpty) {
      developer.log(
        'Não foi possível obter o cliente autenticado.',
        name: 'TripRequestController',
      );
      state = state.copyWith(failure: TripRequestFailure.missingData);
      return;
    }
    if (draft == null ||
        draft.pickupLatitude == null ||
        draft.pickupLongitude == null ||
        draft.pickupAddress == null ||
        draft.transportType == null ||
        tariff == null ||
        estimatedTotalCents == null) {
      developer.log(
        'Dados insuficientes para criar viagem.',
        name: 'TripRequestController',
      );
      state = state.copyWith(failure: TripRequestFailure.missingData);
      return;
    }
    final eligibility = await _validateTripEligibility(
      clientId: clientId,
      estimatedTotalCents: estimatedTotalCents,
    );
    if (!eligibility.isEligible) {
      if (eligibility.status != TripEligibilityStatus.balanceUnavailable) {
        developer.log(
          'CRITICAL: Pedido de viagem rejeitado por saldo. '
          'Estado=${eligibility.status} saldo='
          '${eligibility.balance?.balanceCents} total=$estimatedTotalCents.',
          name: 'TripRequestController',
          level: 1000,
        );
        state = state.copyWith(failure: TripRequestFailure.insufficientFunds);
        return;
      }
      developer.log(
        'Não foi possível validar o saldo do cliente.',
        name: 'TripRequestController',
      );
      state = state.copyWith(failure: TripRequestFailure.requestFailed);
      return;
    }
    state = state.copyWith(isSubmitting: true, failure: null);
    developer.log(
      'A submeter pedido de viagem.',
      name: 'TripRequestController',
    );
    final multiplierSelection = _resolveTariffMultiplier(
      rules: tariff.multiplierRules,
      tripStart: DateTime.now(),
      transportMultiplier: draft.transportType!.multiplier,
    );
    developer.log(
      'Multiplicador aplicado: '
      '${multiplierSelection.multiplier} (regra ${multiplierSelection.id}).',
      name: 'TripRequestController',
    );
    final request = TripRequest(
      clientId: clientId,
      pickup: TripLocation(
        latitude: draft.pickupLatitude!,
        longitude: draft.pickupLongitude!,
        address: draft.pickupAddress!,
      ),
      destination: TripLocation(
        latitude: draft.destinationLatitude,
        longitude: draft.destinationLongitude,
        address: draft.destinationAddress,
      ),
      transportType: TripTransportType(
        id: draft.transportType!.id,
        name: draft.transportType!.name,
      ),
      pricingSnapshot: TripPricingSnapshot(
        baseCents: tariff.baseCents,
        perKmCents: tariff.perKmCents,
        perMinCents: tariff.perMinCents,
        perWaitMinCents: tariff.perWaitMinCents,
        lateCancellationFeeCents: tariff.penaltyFees.lateCancellationCents,
        noShowFeeCents: tariff.penaltyFees.noShowCents,
        appliedMultiplierId: multiplierSelection.id,
        appliedMultiplier: multiplierSelection.multiplier,
        estimatedTotalCents: estimatedTotalCents,
      ),
    );
    try {
      final hasAvailableDrivers = await _checkDriverAvailability();
      if (!hasAvailableDrivers) {
        developer.log(
          'CRITICAL: Pedido de viagem bloqueado por ausência de motoristas.',
          name: 'TripRequestController',
          level: 1000,
        );
        state = state.copyWith(
          isSubmitting: false,
          failure: TripRequestFailure.noDrivers,
        );
        return;
      }
      final trip = await _requestTrip(request);
      state = state.copyWith(isSubmitting: false, trip: trip, failure: null);
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao criar pedido de viagem: $error',
        name: 'TripRequestController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isSubmitting: false,
        failure: TripRequestFailure.requestFailed,
      );
    }
  }
}

final tripRequestProvider =
    StateNotifierProvider.autoDispose<TripRequestController, TripRequestState>((
      ref,
    ) {
      return TripRequestController(
        requestTrip: ref.watch(requestTripProvider),
        getCurrentUserId: ref.watch(getCurrentUserIdProvider),
        resolveTariffMultiplier: ref.watch(resolveTariffMultiplierProvider),
        validateTripEligibility: ref.watch(validateTripEligibilityProvider),
        checkDriverAvailability: ref.watch(checkDriverAvailabilityProvider),
      );
    });
