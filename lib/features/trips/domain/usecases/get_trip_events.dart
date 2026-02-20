import 'dart:developer' as developer;

import '../entities/trip_event.dart';
import '../entities/trip_event_type.dart';
import '../repositories/trip_event_repository.dart';

class GetTripEvents {
  const GetTripEvents(this._repository);

  final TripEventRepository _repository;

  Future<List<TripEvent>> call({required String tripId}) async {
    developer.log(
      'A obter eventos da viagem $tripId.',
      name: 'GetTripEvents',
    );
    final events = await _repository.fetchEvents(tripId: tripId);
    final transitionEvents = events
        .where((event) => event.type == TripEventType.stateTransition)
        .toList();
    transitionEvents.sort((a, b) {
      final aDate = a.createdAt;
      final bDate = b.createdAt;
      if (aDate == null && bDate == null) {
        return 0;
      }
      if (aDate == null) {
        return 1;
      }
      if (bDate == null) {
        return -1;
      }
      return aDate.compareTo(bDate);
    });
    return _deduplicateAdjacentTransitions(transitionEvents);
  }

  List<TripEvent> _deduplicateAdjacentTransitions(List<TripEvent> events) {
    if (events.isEmpty) {
      return events;
    }
    final deduplicated = <TripEvent>[events.first];
    for (final event in events.skip(1)) {
      final previous = deduplicated.last;
      if (previous.fromState == event.fromState &&
          previous.toState == event.toState) {
        developer.log(
          'Evento de transição duplicado ignorado para ${event.tripId}: '
          '${event.fromState.name} -> ${event.toState.name}.',
          name: 'GetTripEvents',
          level: 1000,
        );
        continue;
      }
      deduplicated.add(event);
    }
    return deduplicated;
  }
}
