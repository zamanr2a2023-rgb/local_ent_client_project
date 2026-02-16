import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/domain/entities/trip.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/request_trip_extension.dart';

class TripExtensionRequestState {
  const TripExtensionRequestState({
    this.isSubmitting = false,
    this.didRequest = false,
    this.errorMessage,
  });

  final bool isSubmitting;
  final bool didRequest;
  final String? errorMessage;

  TripExtensionRequestState copyWith({
    bool? isSubmitting,
    bool? didRequest,
    String? errorMessage,
  }) {
    return TripExtensionRequestState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      didRequest: didRequest ?? this.didRequest,
      errorMessage: errorMessage,
    );
  }
}

class TripExtensionRequestController
    extends StateNotifier<TripExtensionRequestState> {
  TripExtensionRequestController(this._requestTripExtension)
    : super(const TripExtensionRequestState());

  final RequestTripExtension _requestTripExtension;

  Future<void> requestExtension({required Trip trip}) async {
    if (state.isSubmitting) {
      return;
    }
    developer.log(
      'Cliente a solicitar extensão na viagem ${trip.id}.',
      name: 'TripExtensionRequestController',
    );
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      await _requestTripExtension(trip: trip);
      state = state.copyWith(isSubmitting: false, didRequest: true);
    } catch (error) {
      developer.log(
        'Erro ao solicitar extensão: $error',
        name: 'TripExtensionRequestController',
      );
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: error.toString(),
      );
    }
  }

  void clearOutcome() {
    state = state.copyWith(errorMessage: null, didRequest: false);
  }
}

final tripExtensionRequestProvider =
    StateNotifierProvider<
      TripExtensionRequestController,
      TripExtensionRequestState
    >((ref) {
      return TripExtensionRequestController(
        ref.watch(requestTripExtensionProvider),
      );
    });
