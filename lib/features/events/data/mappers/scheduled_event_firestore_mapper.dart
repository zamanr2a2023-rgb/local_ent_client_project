import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/scheduled_event.dart';
import '../../domain/entities/scheduled_event_status.dart';
import '../../domain/entities/scheduled_event_target_type.dart';

class ScheduledEventFirestoreMapper {
  const ScheduledEventFirestoreMapper();

  ScheduledEvent fromJson(Map<String, dynamic> json, {required String id}) {
    final targetType = _targetTypeFromValue(json['targetType']?.toString());
    final status = _statusFromValue(json['status']?.toString());
    final scheduledAt = json['scheduledAt'];
    final createdAt = json['createdAt'];
    final updatedAt = json['updatedAt'];

    if (targetType == null || status == null || scheduledAt == null) {
      throw ArgumentError('Evento $id com dados inválidos.');
    }

    return ScheduledEvent(
      id: id,
      targetType: targetType,
      targetId: json['targetId']?.toString(),
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      scheduledAt: (scheduledAt as Timestamp).toDate(),
      createdByAdminId: json['createdByAdminId']?.toString() ?? '',
      status: status,
      createdAt: createdAt is Timestamp ? createdAt.toDate() : null,
      updatedAt: updatedAt is Timestamp ? updatedAt.toDate() : null,
    );
  }

  Map<String, dynamic> toCreateJson(ScheduledEvent event) {
    return {
      'targetType': _targetTypeToValue(event.targetType),
      if (event.targetId != null) 'targetId': event.targetId,
      'title': event.title,
      'message': event.message,
      'scheduledAt': Timestamp.fromDate(event.scheduledAt),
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
}
