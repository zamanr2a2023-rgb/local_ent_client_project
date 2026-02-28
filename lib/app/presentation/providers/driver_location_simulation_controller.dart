import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/providers/driver_location_simulation_preferences_service_provider.dart';

final driverLocationSimulationControllerProvider =
    AutoDisposeAsyncNotifierProvider<DriverLocationSimulationController, bool>(
      DriverLocationSimulationController.new,
    );

class DriverLocationSimulationController
    extends AutoDisposeAsyncNotifier<bool> {
  @override
  Future<bool> build() {
    return ref.read(driverLocationSimulationPreferencesServiceProvider).read();
  }

  Future<void> setEnabled(bool enabled) async {
    developer.log(
      'Pedido para atualizar simulação de localização do motorista para $enabled.',
      name: 'DriverLocationSimulationController',
    );
    final previous = state.valueOrNull ?? false;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref
          .read(driverLocationSimulationPreferencesServiceProvider)
          .write(enabled);
      return enabled;
    });
    if (state.hasError) {
      state = AsyncValue.data(previous);
    }
  }
}
