import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/usecases/close_trip_extension_flow.dart';
import '../../../trips/domain/usecases/end_trip_extension_early.dart';
import '../../../trips/domain/usecases/request_post_charge_trip_extension.dart';

class ClientPostChargeExtensionActionState {
  const ClientPostChargeExtensionActionState({
    this.isSubmitting = false,
    this.errorMessage,
    this.successMessage,
  });

  final bool isSubmitting;
  final String? errorMessage;
  final String? successMessage;

  ClientPostChargeExtensionActionState copyWith({
    bool? isSubmitting,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return ClientPostChargeExtensionActionState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage: clearSuccess
          ? null
          : successMessage ?? this.successMessage,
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
    );
    try {
      await _requestPostChargeTripExtension(
        trip: trip,
        durationMinutes: durationMinutes,
      );
      state = state.copyWith(
        isSubmitting: false,
        successMessage: 'Pedido de prolongamento enviado ao motorista.',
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
    );
    try {
      await _closeTripExtensionFlow(tripId: tripId);
      state = state.copyWith(
        isSubmitting: false,
        successMessage: 'Prolongamento encerrado.',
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
    );
    try {
      await _endTripExtensionEarly(tripId: tripId);
      state = state.copyWith(
        isSubmitting: false,
        successMessage: 'Pedido de término enviado. A aplicar cobrança.',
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
    state = state.copyWith(clearError: true, clearSuccess: true);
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
