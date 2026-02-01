import 'dart:developer' as developer;

import '../entities/trip_event.dart';
import '../entities/trip_state.dart';
import '../repositories/trip_event_repository.dart';
import '../repositories/trip_repository.dart';
import '../services/trip_id_generator.dart';
import '../services/trip_state_machine.dart';

class TransitionTripState {
  TransitionTripState(
    this._tripRepository,
    this._tripEventRepository,
    this._tripIdGenerator,
    this._stateMachine,
  );

  final TripRepository _tripRepository;
  final TripEventRepository _tripEventRepository;
  final TripIdGenerator _tripIdGenerator;
  final TripStateMachine _stateMachine;

  Future<void> call({
    required String tripId,
    required TripState toState,
    required String actorId,
    String? reason,
    String? assignedDriverId,
    int? assignmentAttempt,
  }) async {
    final trip = await _tripRepository.fetchTrip(tripId);
    if (trip == null) {
      developer.log(
        'Viagem $tripId não encontrada para transição.',
        name: 'TransitionTripState',
      );
      throw StateError('Trip not found');
    }
    final fromState = trip.state;
    if (!_stateMachine.canTransition(fromState, toState)) {
      developer.log(
        'Transição inválida de $fromState para $toState em $tripId.',
        name: 'TransitionTripState',
      );
      throw StateError('Invalid trip state transition');
    }
    developer.log(
      'A transitar viagem $tripId de $fromState para $toState.',
      name: 'TransitionTripState',
    );
    await _tripRepository.updateTripStatus(
      tripId: tripId,
      state: toState,
      actorId: actorId,
      reason: reason,
      assignedDriverId: assignedDriverId,
      assignmentAttempt: assignmentAttempt,
    );
    final event = TripEvent(
      id: _tripIdGenerator.generateTripEventId(tripId),
      tripId: tripId,
      fromState: fromState,
      toState: toState,
      actorId: actorId,
    );
    await _tripEventRepository.recordEvent(event);
    developer.log(
      'Evento registado para transição $fromState -> $toState.',
      name: 'TransitionTripState',
    );
  }
}
