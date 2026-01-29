import 'audit_action_type.dart';

class AuditEntryDraft {
  const AuditEntryDraft({
    required this.actionType,
    required this.adminId,
    required this.adminName,
    required this.reason,
    required this.beforeValues,
    required this.afterValues,
    this.subject,
  });

  final AuditActionType actionType;
  final String adminId;
  final String adminName;
  final String reason;
  final Map<String, dynamic> beforeValues;
  final Map<String, dynamic> afterValues;
  final String? subject;
}
