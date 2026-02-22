import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/entities/post_charge_extension_action_result.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/usecases/respond_post_charge_trip_extension.dart';

enum DriverPostChargeExtensionActionSuccess {
  accepted,
  declined,
}

class DriverPostChargeExtensionActionState {
  const DriverPostChargeExtensionActionState({
    this.isSubmitting = false,
    this.errorMessage,
    this.success,
    this.lastResult,
  });

  final bool isSubmitting;
  final String? errorMessage;
  final DriverPostChargeExtensionActionSuccess? success;
  final PostChargeExtensionActionResult? lastResult;

  DriverPostChargeExtensionActionState copyWith({
    bool? isSubmitting,
    String? errorMessage,
    DriverPostChargeExtensionActionSuccess? success,
    PostChargeExtensionActionResult? lastResult,
    bool clearError = false,
    bool clearSuccess = false,
    bool clearLastResult = false,
  }) {
    return DriverPostChargeExtensionActionState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      success: clearSuccess ? null : success ?? this.success,
      lastResult: clearLastResult ? null : lastResult ?? this.lastResult,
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
      clearLastResult: true,
    );
    try {
      final result = await _respondPostChargeTripExtension(
        trip: trip,
        isAccepted: isAccepted,
      );
      state = state.copyWith(
        isSubmitting: false,
        success: isAccepted
            ? DriverPostChargeExtensionActionSuccess.accepted
            : DriverPostChargeExtensionActionSuccess.declined,
        lastResult: result,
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
    state = state.copyWith(
      clearError: true,
      clearSuccess: true,
      clearLastResult: true,
    );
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
