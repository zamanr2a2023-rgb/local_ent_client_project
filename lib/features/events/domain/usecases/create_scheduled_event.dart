import 'dart:developer' as developer;

import '../entities/scheduled_event.dart';
import '../entities/scheduled_event_draft.dart';
import '../entities/scheduled_event_target_type.dart';
import '../repositories/scheduled_event_repository.dart';
import '../services/scheduled_event_id_generator.dart';

class CreateScheduledEvent {
  CreateScheduledEvent(this._repository, this._idGenerator);

  final ScheduledEventRepository _repository;
  final ScheduledEventIdGenerator _idGenerator;

  Future<ScheduledEvent> call(ScheduledEventDraft draft) async {
    if (draft.title.trim().isEmpty || draft.message.trim().isEmpty) {
      throw ArgumentError('Título e mensagem são obrigatórios.');
    }
    if (draft.targetType != ScheduledEventTargetType.broadcast &&
        (draft.targetId == null || draft.targetId!.trim().isEmpty)) {
      throw ArgumentError('O alvo do evento é obrigatório.');
    }
    final eventId = _idGenerator.generateEventId();
    final event = ScheduledEvent(
      id: eventId,
      targetType: draft.targetType,
      targetId: draft.targetId,
      title: draft.title,
      message: draft.message,
      scheduledAt: draft.scheduledAt,
      createdByAdminId: draft.createdByAdminId,
      status: draft.status,
    );
    developer.log(
      'A criar evento $eventId para ${draft.targetType.name}.',
      name: 'CreateScheduledEvent',
    );
    await _repository.createEvent(event);
    return event;
  }
}
