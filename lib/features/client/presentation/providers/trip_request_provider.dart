import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../pricing/domain/entities/tariff.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/check_driver_availability.dart';
import '../../../trips/domain/usecases/can_execute_critical_trip_action.dart';
import '../../../trips/domain/usecases/request_trip.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../application/providers/client_domain_providers.dart';
import '../../domain/entities/trip_draft.dart';
import '../../domain/usecases/validate_trip_eligibility.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../domain/usecases/build_trip_request.dart';

enum TripRequestFailure {
  missingData,
  insufficientFunds,
  noDrivers,
  requestFailed,
  offline,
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
    required BuildTripRequest buildTripRequest,
    required ValidateTripEligibility validateTripEligibility,
    required CheckDriverAvailability checkDriverAvailability,
    required CanExecuteCriticalTripAction canExecuteCriticalTripAction,
  }) : _requestTrip = requestTrip,
       _getCurrentUserId = getCurrentUserId,
       _buildTripRequest = buildTripRequest,
       _validateTripEligibility = validateTripEligibility,
       _checkDriverAvailability = checkDriverAvailability,
       _canExecuteCriticalTripAction = canExecuteCriticalTripAction,
       super(const TripRequestState());

  final RequestTrip _requestTrip;
  final GetCurrentUserId _getCurrentUserId;
  final BuildTripRequest _buildTripRequest;
  final ValidateTripEligibility _validateTripEligibility;
  final CheckDriverAvailability _checkDriverAvailability;
  final CanExecuteCriticalTripAction _canExecuteCriticalTripAction;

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
    if (!_canExecuteCriticalTripAction()) {
      developer.log(
        'Pedido de viagem bloqueado por falta de internet.',
        name: 'TripRequestController',
        level: 1000,
      );
      state = state.copyWith(failure: TripRequestFailure.offline);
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
    final buildResult = _buildTripRequest(
      clientId: clientId,
      draft: draft,
      tariff: tariff,
      estimatedTotalCents: estimatedTotalCents,
    );
    if (!buildResult.isSuccess) {
      developer.log(
        'Dados insuficientes para criar viagem.',
        name: 'TripRequestController',
      );
      state = state.copyWith(failure: TripRequestFailure.missingData);
      return;
    }
    final totalCents = estimatedTotalCents!;
    final eligibility = await _validateTripEligibility(
      clientId: clientId,
      estimatedTotalCents: totalCents,
    );
    if (!eligibility.isEligible) {
      if (eligibility.status != TripEligibilityStatus.balanceUnavailable) {
        developer.log(
          'CRITICAL: Pedido de viagem rejeitado por saldo. '
          'Estado=${eligibility.status} saldo='
          '${eligibility.balance?.balanceMinor} total=$estimatedTotalCents.',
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
    final request = buildResult.request!;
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
        buildTripRequest: ref.watch(buildTripRequestProvider),
        validateTripEligibility: ref.watch(validateTripEligibilityProvider),
        checkDriverAvailability: ref.watch(checkDriverAvailabilityProvider),
        canExecuteCriticalTripAction: ref.watch(
          canExecuteCriticalTripActionProvider,
        ),
      );
    });
