import 'dart:developer' as developer;

import '../entities/trip.dart';
import '../entities/trip_extension_status.dart';
import '../entities/trip_state.dart';
import '../repositories/trip_repository.dart';
import 'transition_trip_state.dart';

class RespondTripExtension {
  RespondTripExtension(this._tripRepository, this._transitionTripState);

  final TripRepository _tripRepository;
  final TransitionTripState _transitionTripState;

  Future<void> call({
    required Trip trip,
    required String driverId,
    required bool isAccepted,
  }) async {
    if (trip.state != TripState.extensionWindow ||
        trip.extensionRequest.status != TripExtensionStatus.requested) {
      developer.log(
        'Resposta de extensão inválida para a viagem ${trip.id}.',
        name: 'RespondTripExtension',
      );
      throw StateError('Invalid extension response');
    }
    developer.log(
      'Motorista a responder ao pedido de extensão em ${trip.id}.',
      name: 'RespondTripExtension',
    );
    await _tripRepository.respondTripExtension(
      tripId: trip.id,
      isAccepted: isAccepted,
    );
    if (!isAccepted) {
      await _transitionTripState(
        tripId: trip.id,
        toState: TripState.completed,
        actorId: driverId,
      );
    }
  }
}
