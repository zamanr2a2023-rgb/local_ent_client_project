import '../entities/scheduled_event.dart';

abstract class ScheduledEventRepository {
  Future<void> createEvent(ScheduledEvent event);
  Future<List<ScheduledEvent>> fetchDriverEvents({
    required String driverId,
    required DateTime start,
    required DateTime end,
  });
  Future<List<ScheduledEvent>> fetchBroadcastEvents({
    required DateTime start,
    required DateTime end,
  });
}
