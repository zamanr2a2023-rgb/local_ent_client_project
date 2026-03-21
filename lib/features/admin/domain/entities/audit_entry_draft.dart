import 'audit_action_type.dart';

class AuditEntryDraft {
  const AuditEntryDraft({
    required this.actionType,
    required this.adminId,
    this.adminName,
    this.adminEmail,
    required this.reason,
    required this.beforeValues,
    required this.afterValues,
    this.subject,
    this.subjectDisplayName,
    this.subjectEmail,
  });

  final AuditActionType actionType;
  final String adminId;
  final String? adminName;
  final String? adminEmail;
  final String reason;
  final Map<String, dynamic> beforeValues;
  final Map<String, dynamic> afterValues;
  final String? subject;
  final String? subjectDisplayName;
  final String? subjectEmail;
}
