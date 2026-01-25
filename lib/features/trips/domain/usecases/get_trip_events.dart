import 'dart:developer' as developer;

import '../entities/trip_event.dart';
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
    events.sort((a, b) {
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
    return events;
  }
}
