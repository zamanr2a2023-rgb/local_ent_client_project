import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../pricing/domain/entities/tariff.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/check_driver_availability.dart';
import '../../../trips/domain/usecases/can_execute_critical_trip_action.dart';
import '../../../trips/domain/usecases/request_trip.dart';
import '../../../trips/domain/exceptions/trip_request_exceptions.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../../core/services/preferences/destination_preference_entry.dart';
import '../../../../core/services/preferences/recent_destinations_preferences_service.dart';
import '../../../../core/services/providers/recent_destinations_preferences_service_provider.dart';
import '../../application/providers/client_domain_providers.dart';
import '../../domain/entities/trip_draft.dart';
import '../../domain/usecases/validate_trip_eligibility.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../domain/usecases/build_trip_request.dart';

enum TripRequestFailure {
  missingData,
  limitExceeded,
  requestFailed,
  offline,
}

class TripRequestState {
  final bool isSubmitting;
  final Trip? trip;
  final TripRequestFailure? failure;
  final TripLimitExceededDetails? limitExceededDetails;

  const TripRequestState({
    this.isSubmitting = false,
    this.trip,
    this.failure,
    this.limitExceededDetails,
  });

  TripRequestState copyWith({
    bool? isSubmitting,
    Trip? trip,
    TripRequestFailure? failure,
    TripLimitExceededDetails? limitExceededDetails,
    bool clearLimitExceededDetails = false,
  }) {
    return TripRequestState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      trip: trip ?? this.trip,
      failure: failure,
      limitExceededDetails: clearLimitExceededDetails
          ? null
          : (limitExceededDetails ?? this.limitExceededDetails),
    );
  }
}

class TripRequestController extends StateNotifier<TripRequestState> {
  TripRequestController({
    required RequestTrip requestTrip,
    required GetCurrentUserId getCurrentUserId,
    required BuildTripRequest buildTripRequest,
    required PrecheckTripEligibility precheckTripEligibility,
    required CheckDriverAvailability checkDriverAvailability,
    required CanExecuteCriticalTripAction canExecuteCriticalTripAction,
    required RecentDestinationsPreferencesService
    recentDestinationsPreferencesService,
  }) : _requestTrip = requestTrip,
       _getCurrentUserId = getCurrentUserId,
       _buildTripRequest = buildTripRequest,
       _precheckTripEligibility = precheckTripEligibility,
       _checkDriverAvailability = checkDriverAvailability,
       _canExecuteCriticalTripAction = canExecuteCriticalTripAction,
       _recentDestinationsPreferencesService =
           recentDestinationsPreferencesService,
       super(const TripRequestState());

  final RequestTrip _requestTrip;
  final GetCurrentUserId _getCurrentUserId;
  final BuildTripRequest _buildTripRequest;
  final PrecheckTripEligibility _precheckTripEligibility;
  final CheckDriverAvailability _checkDriverAvailability;
  final CanExecuteCriticalTripAction _canExecuteCriticalTripAction;
  final RecentDestinationsPreferencesService
  _recentDestinationsPreferencesService;

  Future<void> submit({
    required TripDraft? draft,
    required Tariff? tariff,
    required int? estimatedTotalMinor,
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
      state = state.copyWith(
        failure: TripRequestFailure.missingData,
        clearLimitExceededDetails: true,
      );
      return;
    }
    if (!_canExecuteCriticalTripAction()) {
      developer.log(
        'Pedido de viagem bloqueado por falta de internet.',
        name: 'TripRequestController',
        level: 1000,
      );
      await _saveFailedDestinationFromDraft(
        clientId: clientId,
        draft: draft,
        source: 'offline',
      );
      state = state.copyWith(
        failure: TripRequestFailure.offline,
        clearLimitExceededDetails: true,
      );
      return;
    }
    final buildResult = _buildTripRequest(
      clientId: clientId,
      draft: draft,
      tariff: tariff,
      estimatedTotalMinor: estimatedTotalMinor,
    );
    if (!buildResult.isSuccess) {
      developer.log(
        'Dados insuficientes para criar viagem.',
        name: 'TripRequestController',
      );
      state = state.copyWith(
        failure: TripRequestFailure.missingData,
        clearLimitExceededDetails: true,
      );
      return;
    }
    final totalMinor = estimatedTotalMinor!;
    final precheck = await _precheckTripEligibility(
      clientId: clientId,
      estimatedTotalMinor: totalMinor,
    );
    if (!precheck.isEligible &&
        precheck.status == TripEligibilityPrecheckStatus.balanceUnavailable) {
      developer.log(
        'Pre-check informativo sem saldo disponível; backend decide elegibilidade.',
        name: 'TripRequestController',
      );
    } else if (!precheck.isEligible) {
      developer.log(
        'Pre-check informativo aponta risco de limite/saldo. '
        'Estado=${precheck.status} saldo=${precheck.balance?.balanceMinor} '
        'estimativa=$estimatedTotalMinor. A decisão final é do backend.',
        name: 'TripRequestController',
      );
    }
    state = state.copyWith(
      isSubmitting: true,
      failure: null,
      clearLimitExceededDetails: true,
    );
    developer.log(
      'A submeter pedido de viagem.',
      name: 'TripRequestController',
    );
    final request = buildResult.request!;
    try {
      final hasAvailableDrivers = await _checkDriverAvailability();
      if (!hasAvailableDrivers) {
        developer.log(
          'Pre-check informativo sem motoristas disponíveis; backend mantém autoridade.',
          name: 'TripRequestController',
        );
      }
      final trip = await _requestTrip(request);
      state = state.copyWith(
        isSubmitting: false,
        trip: trip,
        failure: null,
        clearLimitExceededDetails: true,
      );
    } on TripRequestLimitExceededException catch (error, stackTrace) {
      await _saveFailedDestinationFromDraft(
        clientId: clientId,
        draft: draft,
        source: 'limitExceeded',
      );
      developer.log(
        'Pedido rejeitado por limite no backend: ${error.details.operation}',
        name: 'TripRequestController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isSubmitting: false,
        failure: TripRequestFailure.limitExceeded,
        limitExceededDetails: error.details,
      );
    } catch (error, stackTrace) {
      await _saveFailedDestinationFromDraft(
        clientId: clientId,
        draft: draft,
        source: 'requestFailed',
      );
      developer.log(
        'Erro ao criar pedido de viagem: $error',
        name: 'TripRequestController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isSubmitting: false,
        failure: TripRequestFailure.requestFailed,
        clearLimitExceededDetails: true,
      );
    }
  }

  Future<void> _saveFailedDestinationFromDraft({
    required String clientId,
    required TripDraft? draft,
    required String source,
  }) async {
    final destination = _destinationFromDraft(draft);
    if (destination == null) {
      developer.log(
        'Sem destino válido para guardar após falha do pedido ($source).',
        name: 'TripRequestController',
      );
      return;
    }
    await _recentDestinationsPreferencesService.writeFailedDestination(
      clientId: clientId,
      destination: destination,
    );
    developer.log(
      'CRITICAL: destino falhado guardado após falha do pedido '
      '(clientId=$clientId, source=$source, '
      'key=${_recentDestinationsPreferencesService.destinationKey(destination)}).',
      name: 'TripRequestController',
      level: 1000,
    );
  }

  DestinationPreferenceEntry? _destinationFromDraft(TripDraft? draft) {
    if (draft == null || draft.destinationAddress.trim().isEmpty) {
      return null;
    }
    return DestinationPreferenceEntry(
      latitude: draft.destinationLatitude,
      longitude: draft.destinationLongitude,
      formattedAddress: draft.destinationAddress.trim(),
    );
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
        precheckTripEligibility: ref.watch(precheckTripEligibilityProvider),
        checkDriverAvailability: ref.watch(checkDriverAvailabilityProvider),
        canExecuteCriticalTripAction: ref.watch(
          canExecuteCriticalTripActionProvider,
        ),
        recentDestinationsPreferencesService: ref.watch(
          recentDestinationsPreferencesServiceProvider,
        ),
      );
    });
