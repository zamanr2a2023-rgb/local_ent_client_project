import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/entities/post_charge_extension_action_result.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/usecases/close_trip_extension_flow.dart';
import '../../../trips/domain/usecases/end_trip_extension_early.dart';
import '../../../trips/domain/usecases/request_post_charge_trip_extension.dart';

enum ClientPostChargeExtensionActionSuccess {
  requestSubmitted,
  closed,
  endEarlySubmitted,
}

class ClientPostChargeExtensionActionState {
  const ClientPostChargeExtensionActionState({
    this.isSubmitting = false,
    this.errorMessage,
    this.success,
    this.lastResult,
  });

  final bool isSubmitting;
  final String? errorMessage;
  final ClientPostChargeExtensionActionSuccess? success;
  final PostChargeExtensionActionResult? lastResult;

  ClientPostChargeExtensionActionState copyWith({
    bool? isSubmitting,
    String? errorMessage,
    ClientPostChargeExtensionActionSuccess? success,
    PostChargeExtensionActionResult? lastResult,
    bool clearError = false,
    bool clearSuccess = false,
    bool clearLastResult = false,
  }) {
    return ClientPostChargeExtensionActionState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      success: clearSuccess ? null : success ?? this.success,
      lastResult: clearLastResult ? null : lastResult ?? this.lastResult,
    );
  }
}

class ClientPostChargeExtensionActionController
    extends StateNotifier<ClientPostChargeExtensionActionState> {
  ClientPostChargeExtensionActionController({
    required RequestPostChargeTripExtension requestPostChargeTripExtension,
    required CloseTripExtensionFlow closeTripExtensionFlow,
    required EndTripExtensionEarly endTripExtensionEarly,
  }) : _requestPostChargeTripExtension = requestPostChargeTripExtension,
       _closeTripExtensionFlow = closeTripExtensionFlow,
       _endTripExtensionEarly = endTripExtensionEarly,
       super(const ClientPostChargeExtensionActionState());

  final RequestPostChargeTripExtension _requestPostChargeTripExtension;
  final CloseTripExtensionFlow _closeTripExtensionFlow;
  final EndTripExtensionEarly _endTripExtensionEarly;

  Future<void> requestDuration({
    required Trip trip,
    required int durationMinutes,
  }) async {
    if (state.isSubmitting) {
      return;
    }
    developer.log(
      'Cliente a pedir extensão pós-cobrança '
      '(trip=${trip.id}, minutos=$durationMinutes).',
      name: 'ClientPostChargeExtensionActionController',
    );
    state = state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
      clearLastResult: true,
    );
    try {
      final result = await _requestPostChargeTripExtension(
        trip: trip,
        durationMinutes: durationMinutes,
      );
      state = state.copyWith(
        isSubmitting: false,
        success: ClientPostChargeExtensionActionSuccess.requestSubmitted,
        lastResult: result,
      );
    } catch (error) {
      developer.log(
        'Erro ao pedir extensão pós-cobrança: $error',
        name: 'ClientPostChargeExtensionActionController',
      );
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> closeFlow({required String tripId}) async {
    if (state.isSubmitting) {
      return;
    }
    developer.log(
      'Cliente a fechar loop de extensão pós-cobrança (trip=$tripId).',
      name: 'ClientPostChargeExtensionActionController',
    );
    state = state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
      clearLastResult: true,
    );
    try {
      final result = await _closeTripExtensionFlow(tripId: tripId);
      state = state.copyWith(
        isSubmitting: false,
        success: ClientPostChargeExtensionActionSuccess.closed,
        lastResult: result,
      );
    } catch (error) {
      developer.log(
        'Erro ao fechar loop de extensão pós-cobrança: $error',
        name: 'ClientPostChargeExtensionActionController',
      );
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> endEarly({required String tripId}) async {
    if (state.isSubmitting) {
      return;
    }
    developer.log(
      'Cliente a terminar extensão antecipadamente (trip=$tripId).',
      name: 'ClientPostChargeExtensionActionController',
    );
    state = state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
      clearLastResult: true,
    );
    try {
      final result = await _endTripExtensionEarly(tripId: tripId);
      state = state.copyWith(
        isSubmitting: false,
        success: ClientPostChargeExtensionActionSuccess.endEarlySubmitted,
        lastResult: result,
      );
    } catch (error) {
      developer.log(
        'Erro ao terminar extensão antecipadamente: $error',
        name: 'ClientPostChargeExtensionActionController',
      );
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: error.toString(),
      );
    }
  }

  void clearOutcome() {
    state = state.copyWith(
      clearError: true,
      clearSuccess: true,
      clearLastResult: true,
    );
  }
}

final clientPostChargeExtensionActionControllerProvider =
    StateNotifierProvider<
      ClientPostChargeExtensionActionController,
      ClientPostChargeExtensionActionState
    >((ref) {
      return ClientPostChargeExtensionActionController(
        requestPostChargeTripExtension: ref.watch(
          requestPostChargeTripExtensionProvider,
        ),
        closeTripExtensionFlow: ref.watch(closeTripExtensionFlowProvider),
        endTripExtensionEarly: ref.watch(endTripExtensionEarlyProvider),
      );
    });
