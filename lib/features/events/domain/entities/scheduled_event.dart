import 'scheduled_event_status.dart';
import 'scheduled_event_target_type.dart';

class ScheduledEvent {
  const ScheduledEvent({
    required this.id,
    required this.targetType,
    required this.title,
    required this.message,
    required this.scheduledAt,
    required this.reminderOffsetsMinutes,
    required this.createdByAdminId,
    required this.status,
    this.targetIds,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final ScheduledEventTargetType targetType;
  final List<String>? targetIds;
  final String title;
  final String message;
  final DateTime scheduledAt;
  final List<int> reminderOffsetsMinutes;
  final String createdByAdminId;
  final ScheduledEventStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}
