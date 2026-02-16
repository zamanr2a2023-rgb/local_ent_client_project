import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/respond_trip_surcharge.dart';
import '../../../trips/domain/usecases/can_execute_critical_trip_action.dart';

class TripSurchargeResponseState {
  const TripSurchargeResponseState({
    this.isSubmitting = false,
    this.didRespond = false,
    this.isApproved,
    this.errorMessage,
  });

  final bool isSubmitting;
  final bool didRespond;
  final bool? isApproved;
  final String? errorMessage;

  TripSurchargeResponseState copyWith({
    bool? isSubmitting,
    bool? didRespond,
    bool? isApproved,
    String? errorMessage,
  }) {
    return TripSurchargeResponseState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      didRespond: didRespond ?? this.didRespond,
      isApproved: isApproved,
      errorMessage: errorMessage,
    );
  }
}

class TripSurchargeResponseController
    extends StateNotifier<TripSurchargeResponseState> {
  TripSurchargeResponseController(
    this._respondTripSurcharge,
    this._getCurrentUserId,
    this._canExecuteCriticalTripAction,
  ) : super(const TripSurchargeResponseState());

  final RespondTripSurcharge _respondTripSurcharge;
  final GetCurrentUserId _getCurrentUserId;
  final CanExecuteCriticalTripAction _canExecuteCriticalTripAction;

  Future<void> respond({required Trip trip, required bool isApproved}) async {
    if (state.isSubmitting) {
      return;
    }
    if (!_canExecuteCriticalTripAction()) {
      developer.log(
        'Resposta de sobretaxa bloqueada por falta de internet para ${trip.id}.',
        name: 'TripSurchargeResponseController',
        level: 1000,
      );
      state = state.copyWith(
        errorMessage: 'Sem internet. Volte a tentar quando a ligação voltar.',
      );
      return;
    }
    final clientId = _getCurrentUserId();
    if (clientId == null || clientId.isEmpty) {
      developer.log(
        'Sem clientId para responder à sobretaxa.',
        name: 'TripSurchargeResponseController',
      );
      state = state.copyWith(errorMessage: 'CLIENT_ID_INDISPONIVEL');
      return;
    }
    developer.log(
      'Cliente a responder à sobretaxa da viagem ${trip.id}.',
      name: 'TripSurchargeResponseController',
    );
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      await _respondTripSurcharge(
        trip: trip,
        clientId: clientId,
        isApproved: isApproved,
      );
      state = state.copyWith(
        isSubmitting: false,
        didRespond: true,
        isApproved: isApproved,
      );
    } catch (error) {
      developer.log(
        'Erro ao responder à sobretaxa ${trip.id}: $error',
        name: 'TripSurchargeResponseController',
      );
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: error.toString(),
      );
    }
  }

  void clearOutcome() {
    state = state.copyWith(
      didRespond: false,
      isApproved: null,
      errorMessage: null,
    );
  }
}

final tripSurchargeResponseProvider =
    StateNotifierProvider<
      TripSurchargeResponseController,
      TripSurchargeResponseState
    >((ref) {
      return TripSurchargeResponseController(
        ref.watch(respondTripSurchargeProvider),
        ref.watch(getCurrentUserIdProvider),
        ref.watch(canExecuteCriticalTripActionProvider),
      );
    });
