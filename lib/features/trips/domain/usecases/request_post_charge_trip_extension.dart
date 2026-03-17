import 'dart:developer' as developer;

import '../entities/post_charge_extension_action_result.dart';
import '../entities/trip.dart';
import '../entities/trip_post_charge_extension_status.dart';
import '../entities/trip_state.dart';
import '../repositories/trip_repository.dart';
import '../services/post_charge_extension_duration_policy.dart';

class RequestPostChargeTripExtension {
  const RequestPostChargeTripExtension(this._repository);

  final TripRepository _repository;

  Future<PostChargeExtensionActionResult> call({
    required Trip trip,
    required int durationMinutes,
  }) async {
    if (!PostChargeExtensionDurationPolicy.isValid(durationMinutes)) {
      developer.log(
        'Duração inválida para extensão pós-cobrança '
        '(trip=${trip.id}, minutos=$durationMinutes).',
        name: 'RequestPostChargeTripExtension',
      );
      throw ArgumentError.value(durationMinutes, 'durationMinutes');
    }
    if (trip.state != TripState.chargeApplied) {
      developer.log(
        'Pedido de extensão pós-cobrança rejeitado por estado inválido '
        '(trip=${trip.id}, state=${trip.state.name}).',
        name: 'RequestPostChargeTripExtension',
      );
      throw StateError('Invalid trip state for post-charge extension');
    }
    final flow = trip.postChargeExtension;
    if (!flow.isActive ||
        flow.status != TripPostChargeExtensionStatus.clientPrompt) {
      developer.log(
        'Pedido de extensão pós-cobrança rejeitado por fluxo inválido '
        '(trip=${trip.id}, isActive=${flow.isActive}, status=${flow.status.name}).',
        name: 'RequestPostChargeTripExtension',
      );
      throw StateError('Post-charge extension is not requestable');
    }
    developer.log(
      'A solicitar extensão pós-cobrança '
      '(trip=${trip.id}, minutos=$durationMinutes, cicloAtual=${flow.currentCycle?.cycleIndex}).',
      name: 'RequestPostChargeTripExtension',
    );
    return _repository.requestTripExtension(
      tripId: trip.id,
      durationMinutes: durationMinutes,
    );
  }
}
