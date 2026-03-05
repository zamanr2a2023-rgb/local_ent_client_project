import 'dart:developer' as developer;

import '../../../../core/domain/value_objects/reminder_offset_policy.dart';
import '../entities/scheduled_event.dart';
import '../entities/scheduled_event_draft.dart';
import '../entities/scheduled_event_target_type.dart';
import '../repositories/scheduled_event_repository.dart';
import '../services/scheduled_event_id_generator.dart';

class CreateScheduledEvent {
  CreateScheduledEvent(this._repository, this._idGenerator);

  final ScheduledEventRepository _repository;
  final ScheduledEventIdGenerator _idGenerator;
  static const int _defaultReminderOffsetMinutes =
      ReminderOffsetPolicy.defaultEventOffsetMinutes;
  static const int _minReminderOffsetMinutes = ReminderOffsetPolicy.minMinutes;
  static const int _maxReminderOffsetMinutes =
      ReminderOffsetPolicy.maxWriteMinutes;
  static const int _maxReminderOffsetsPerEvent =
      ReminderOffsetPolicy.maxOffsetsPerEntity;
  static const int _maxTargetIdsPerEvent = 200;

  Future<ScheduledEvent> call(ScheduledEventDraft draft) async {
    if (draft.title.trim().isEmpty || draft.message.trim().isEmpty) {
      throw ArgumentError('Título e mensagem são obrigatórios.');
    }
    final targetIds = _normalizeTargetIds(draft.targetIds);
    _validateTargetIds(targetType: draft.targetType, targetIds: targetIds);
    final reminderOffsetsMinutes = _normalizeReminderOffsets(
      draft.reminderOffsetsMinutes,
    );
    final eventId = _idGenerator.generateEventId();
    final event = ScheduledEvent(
      id: eventId,
      targetType: draft.targetType,
      targetIds: targetIds.isEmpty ? null : targetIds,
      title: draft.title,
      message: draft.message,
      scheduledAt: draft.scheduledAt,
      reminderOffsetsMinutes: reminderOffsetsMinutes,
      createdByAdminId: draft.createdByAdminId,
      status: draft.status,
    );
    developer.log(
      'A criar evento $eventId para ${draft.targetType.name} com ${targetIds.length} destinos.',
      name: 'CreateScheduledEvent',
    );
    await _repository.createEvent(event);
    return event;
  }

  void _validateTargetIds({
    required ScheduledEventTargetType targetType,
    required List<String> targetIds,
  }) {
    if (targetType == ScheduledEventTargetType.broadcast) {
      if (targetIds.isNotEmpty) {
        throw ArgumentError(
          'Eventos broadcast não podem incluir destinatários específicos.',
        );
      }
      return;
    }
    if (targetIds.isEmpty) {
      throw ArgumentError('Selecione pelo menos um motorista.');
    }
    if (targetIds.length > _maxTargetIdsPerEvent) {
      throw ArgumentError(
        'Pode selecionar no máximo $_maxTargetIdsPerEvent motoristas.',
      );
    }
  }

  List<String> _normalizeTargetIds(List<String>? rawTargetIds) {
    final uniqueTargetIds = <String>{};
    if (rawTargetIds == null) {
      return const <String>[];
    }
    for (final targetId in rawTargetIds) {
      final normalized = targetId.trim();
      if (normalized.isEmpty) {
        continue;
      }
      uniqueTargetIds.add(normalized);
    }
    final normalizedTargetIds = uniqueTargetIds.toList(growable: false)..sort();
    return normalizedTargetIds;
  }

  List<int> _normalizeReminderOffsets(List<int> rawOffsets) {
    final hasOutOfPolicyOffset = rawOffsets.any(
      (offset) =>
          offset < _minReminderOffsetMinutes ||
          offset > _maxReminderOffsetMinutes,
    );
    if (hasOutOfPolicyOffset) {
      throw ArgumentError(
        'Os lembretes devem estar entre $_minReminderOffsetMinutes e $_maxReminderOffsetMinutes minutos.',
      );
    }

    final normalizedOffsets = rawOffsets.toSet().toList(growable: false)
      ..sort((a, b) => b.compareTo(a));

    if (normalizedOffsets.length > _maxReminderOffsetsPerEvent) {
      throw ArgumentError(
        'Pode definir no máximo $_maxReminderOffsetsPerEvent lembretes por evento.',
      );
    }

    if (normalizedOffsets.isEmpty) {
      return const [_defaultReminderOffsetMinutes];
    }
    return normalizedOffsets;
  }
}
