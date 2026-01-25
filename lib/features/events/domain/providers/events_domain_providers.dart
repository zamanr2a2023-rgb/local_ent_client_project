import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/scheduled_event_repository.dart';
import '../services/scheduled_event_id_generator.dart';
import '../usecases/create_scheduled_event.dart';
import '../usecases/get_driver_daily_events.dart';

final scheduledEventRepositoryProvider = Provider<ScheduledEventRepository>((ref) {
  throw UnimplementedError('ScheduledEventRepository deve ser fornecido.');
});

final scheduledEventIdGeneratorProvider = Provider<ScheduledEventIdGenerator>((ref) {
  throw UnimplementedError('ScheduledEventIdGenerator deve ser fornecido.');
});

final createScheduledEventProvider = Provider<CreateScheduledEvent>((ref) {
  return CreateScheduledEvent(
    ref.watch(scheduledEventRepositoryProvider),
    ref.watch(scheduledEventIdGeneratorProvider),
  );
});

final getDriverDailyEventsProvider = Provider<GetDriverDailyEvents>((ref) {
  return GetDriverDailyEvents(ref.watch(scheduledEventRepositoryProvider));
});
