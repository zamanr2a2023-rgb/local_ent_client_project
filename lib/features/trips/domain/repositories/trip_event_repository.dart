import '../entities/trip_event.dart';

abstract class TripEventRepository {
  Future<TripEvent?> fetchEvent({
    required String tripId,
    required String eventId,
  });

  Future<List<TripEvent>> fetchEvents({required String tripId});

  Future<void> recordEvent(TripEvent event);
}
