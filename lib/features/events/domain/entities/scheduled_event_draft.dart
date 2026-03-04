import 'scheduled_event_status.dart';
import 'scheduled_event_target_type.dart';

class ScheduledEventDraft {
  const ScheduledEventDraft({
    required this.targetType,
    required this.title,
    required this.message,
    required this.scheduledAt,
    required this.reminderOffsetsMinutes,
    required this.createdByAdminId,
    required this.status,
    this.targetIds,
  });

  final ScheduledEventTargetType targetType;
  final List<String>? targetIds;
  final String title;
  final String message;
  final DateTime scheduledAt;
  final List<int> reminderOffsetsMinutes;
  final String createdByAdminId;
  final ScheduledEventStatus status;
}
