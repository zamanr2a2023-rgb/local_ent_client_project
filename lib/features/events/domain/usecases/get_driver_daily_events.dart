import 'dart:developer' as developer;

import '../entities/scheduled_event.dart';
import '../repositories/scheduled_event_repository.dart';

class GetDriverDailyEvents {
  GetDriverDailyEvents(this._repository);

  final ScheduledEventRepository _repository;

  Future<List<ScheduledEvent>> call({
    required String driverId,
    required DateTime date,
  }) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
    developer.log(
      'A obter eventos diários para motorista $driverId.',
      name: 'GetDriverDailyEvents',
    );
    final driverEvents = await _repository.fetchDriverEvents(
      driverId: driverId,
      start: start,
      end: end,
    );
    final broadcastEvents = await _repository.fetchBroadcastEvents(
      start: start,
      end: end,
    );
    final allEvents = [...driverEvents, ...broadcastEvents];
    allEvents.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return allEvents;
  }
}
