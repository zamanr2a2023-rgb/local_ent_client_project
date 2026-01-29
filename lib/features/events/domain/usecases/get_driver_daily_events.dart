import 'dart:developer' as developer;

import '../../../../core/domain/entities/sort_order.dart';
import '../entities/scheduled_event.dart';
import '../repositories/scheduled_event_repository.dart';

class GetDriverDailyEvents {
  GetDriverDailyEvents(this._repository);

  final ScheduledEventRepository _repository;

  Future<List<ScheduledEvent>> call({
    required String driverId,
    required DateTime date,
    SortOrder sortOrder = SortOrder.descending,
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
    allEvents.sort((a, b) {
      final comparison = a.scheduledAt.compareTo(b.scheduledAt);
      return sortOrder == SortOrder.ascending ? comparison : -comparison;
    });
    return allEvents;
  }
}
