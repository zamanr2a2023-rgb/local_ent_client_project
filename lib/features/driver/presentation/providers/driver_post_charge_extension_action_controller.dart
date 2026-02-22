import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/usecases/respond_post_charge_trip_extension.dart';

class DriverPostChargeExtensionActionState {
  const DriverPostChargeExtensionActionState({
    this.isSubmitting = false,
    this.errorMessage,
    this.successMessage,
  });

  final bool isSubmitting;
  final String? errorMessage;
  final String? successMessage;

  DriverPostChargeExtensionActionState copyWith({
    bool? isSubmitting,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return DriverPostChargeExtensionActionState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage: clearSuccess
          ? null
          : successMessage ?? this.successMessage,
    );
  }
}

class DriverPostChargeExtensionActionController
    extends StateNotifier<DriverPostChargeExtensionActionState> {
  DriverPostChargeExtensionActionController({
    required RespondPostChargeTripExtension respondPostChargeTripExtension,
  }) : _respondPostChargeTripExtension = respondPostChargeTripExtension,
       super(const DriverPostChargeExtensionActionState());

  final RespondPostChargeTripExtension _respondPostChargeTripExtension;

  Future<void> respond({
    required Trip trip,
    required bool isAccepted,
  }) async {
    if (state.isSubmitting) {
      return;
    }
    developer.log(
      'Motorista a responder extensão pós-cobrança '
      '(trip=${trip.id}, accepted=$isAccepted).',
      name: 'DriverPostChargeExtensionActionController',
    );
    state = state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    );
    try {
      await _respondPostChargeTripExtension(trip: trip, isAccepted: isAccepted);
      state = state.copyWith(
        isSubmitting: false,
        successMessage: isAccepted
            ? 'Prolongamento aceite.'
            : 'Prolongamento recusado.',
      );
    } catch (error) {
      developer.log(
        'Erro ao responder extensão pós-cobrança: $error',
        name: 'DriverPostChargeExtensionActionController',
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

final driverPostChargeExtensionActionControllerProvider =
    StateNotifierProvider<
      DriverPostChargeExtensionActionController,
      DriverPostChargeExtensionActionState
    >((ref) {
      return DriverPostChargeExtensionActionController(
        respondPostChargeTripExtension: ref.watch(
          respondPostChargeTripExtensionProvider,
        ),
      );
    });
