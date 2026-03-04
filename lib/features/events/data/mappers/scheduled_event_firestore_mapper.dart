import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/scheduled_event.dart';
import '../../domain/entities/scheduled_event_status.dart';
import '../../domain/entities/scheduled_event_target_type.dart';

class ScheduledEventFirestoreMapper {
  const ScheduledEventFirestoreMapper();
  static const int _defaultReminderOffsetMinutes = 15;
  static const int _minReminderOffsetMinutes = 1;
  static const int _maxReminderOffsetMinutes = 180;
  static const int _maxReminderOffsetsPerEvent = 5;
  static const int _maxTargetIdsPerEvent = 200;

  ScheduledEvent fromJson(Map<String, dynamic> json, {required String id}) {
    final targetType = _targetTypeFromValue(json['targetType']?.toString());
    final status = _statusFromValue(json['status']?.toString());
    final scheduledAt = json['scheduledAt'];
    final createdAt = json['createdAt'];
    final updatedAt = json['updatedAt'];
    final reminderOffsetsMinutes = _normalizeReminderOffsets(
      json['reminderOffsetsMinutes'],
    );

    if (targetType == null || status == null || scheduledAt == null) {
      throw ArgumentError('Evento $id com dados inválidos.');
    }

    return ScheduledEvent(
      id: id,
      targetType: targetType,
      targetIds: _normalizeTargetIds(json['targetIds']),
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      scheduledAt: (scheduledAt as Timestamp).toDate(),
      reminderOffsetsMinutes: reminderOffsetsMinutes,
      createdByAdminId: json['createdByAdminId']?.toString() ?? '',
      status: status,
      createdAt: createdAt is Timestamp ? createdAt.toDate() : null,
      updatedAt: updatedAt is Timestamp ? updatedAt.toDate() : null,
    );
  }

  Map<String, dynamic> toCreateJson(ScheduledEvent event) {
    final targetIds = _normalizeTargetIds(event.targetIds);
    return {
      'targetType': _targetTypeToValue(event.targetType),
      if (targetIds.isNotEmpty) 'targetIds': targetIds,
      'title': event.title,
      'message': event.message,
      'scheduledAt': Timestamp.fromDate(event.scheduledAt),
      'reminderOffsetsMinutes': event.reminderOffsetsMinutes,
      'createdByAdminId': event.createdByAdminId,
      'status': _statusToValue(event.status),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  ScheduledEventTargetType? _targetTypeFromValue(String? value) {
    switch (value) {
      case 'driver':
        return ScheduledEventTargetType.driver;
      case 'client':
        return ScheduledEventTargetType.client;
      case 'vehicle':
        return ScheduledEventTargetType.vehicle;
      case 'broadcast':
        return ScheduledEventTargetType.broadcast;
    }
    return null;
  }

  String _targetTypeToValue(ScheduledEventTargetType type) {
    return type.name;
  }

  ScheduledEventStatus? _statusFromValue(String? value) {
    switch (value) {
      case 'scheduled':
        return ScheduledEventStatus.scheduled;
      case 'cancelled':
        return ScheduledEventStatus.cancelled;
      case 'completed':
        return ScheduledEventStatus.completed;
    }
    return null;
  }

  String _statusToValue(ScheduledEventStatus status) {
    return status.name;
  }

  List<int> _normalizeReminderOffsets(Object? rawValue) {
    if (rawValue is! List) {
      return const [_defaultReminderOffsetMinutes];
    }

    final uniqueOffsets =
        rawValue
            .map((value) {
              if (value is num) {
                return value.toInt();
              }
              return int.tryParse(value.toString());
            })
            .whereType<int>()
            .where(
              (offset) =>
                  offset >= _minReminderOffsetMinutes &&
                  offset <= _maxReminderOffsetMinutes,
            )
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));

    final limitedOffsets = uniqueOffsets
        .take(_maxReminderOffsetsPerEvent)
        .toList(growable: false);

    if (limitedOffsets.isEmpty) {
      return const [_defaultReminderOffsetMinutes];
    }
    return limitedOffsets;
  }

  List<String> _normalizeTargetIds(Object? rawValue) {
    if (rawValue is! List) {
      return const <String>[];
    }

    final uniqueTargetIds =
        rawValue
            .map((value) => value.toString().trim())
            .where((value) => value.isNotEmpty)
            .toSet()
            .toList(growable: false)
          ..sort();

    return uniqueTargetIds.take(_maxTargetIdsPerEvent).toList(growable: false);
  }
}
