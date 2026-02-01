import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/respond_trip_surcharge.dart';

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
  ) : super(const TripSurchargeResponseState());

  final RespondTripSurcharge _respondTripSurcharge;
  final GetCurrentUserId _getCurrentUserId;

  Future<void> respond({
    required Trip trip,
    required bool isApproved,
  }) async {
    if (state.isSubmitting) {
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

final tripSurchargeResponseProvider = StateNotifierProvider<
    TripSurchargeResponseController, TripSurchargeResponseState>((ref) {
  return TripSurchargeResponseController(
    ref.watch(respondTripSurchargeProvider),
    ref.watch(getCurrentUserIdProvider),
  );
});
