import 'dart:developer' as developer;

import '../entities/post_charge_extension_action_result.dart';
import '../entities/trip.dart';
import '../entities/trip_post_charge_extension_status.dart';
import '../entities/trip_state.dart';
import '../repositories/trip_repository.dart';

class RespondPostChargeTripExtension {
  const RespondPostChargeTripExtension(this._repository);

  final TripRepository _repository;

  Future<PostChargeExtensionActionResult> call({
    required Trip trip,
    required bool isAccepted,
  }) async {
    if (trip.state != TripState.chargeApplied) {
      developer.log(
        'Resposta de extensão pós-cobrança rejeitada por estado inválido '
        '(trip=${trip.id}, state=${trip.state.name}).',
        name: 'RespondPostChargeTripExtension',
      );
      throw StateError('Invalid trip state for post-charge extension');
    }
    final flow = trip.postChargeExtension;
    if (!flow.isActive ||
        flow.status != TripPostChargeExtensionStatus.driverPending) {
      developer.log(
        'Resposta de extensão pós-cobrança rejeitada por fluxo inválido '
        '(trip=${trip.id}, isActive=${flow.isActive}, status=${flow.status.name}).',
        name: 'RespondPostChargeTripExtension',
      );
      throw StateError('Post-charge extension response is not allowed');
    }
    developer.log(
      'Motorista a responder extensão pós-cobrança '
      '(trip=${trip.id}, accepted=$isAccepted, ciclo=${flow.currentCycle?.cycleIndex}).',
      name: 'RespondPostChargeTripExtension',
    );
    return _repository.respondTripExtension(
      tripId: trip.id,
      isAccepted: isAccepted,
    );
  }
}
