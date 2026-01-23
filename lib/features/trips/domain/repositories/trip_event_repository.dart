import '../entities/trip_event.dart';

abstract class TripEventRepository {
  Future<TripEvent?> fetchEvent({
    required String tripId,
    required String eventId,
  });

  Future<void> recordEvent(TripEvent event);
}
