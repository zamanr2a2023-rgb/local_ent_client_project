import 'audit_action_type.dart';

class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.actionType,
    required this.adminId,
    required this.adminName,
    required this.reason,
    required this.beforeValues,
    required this.afterValues,
    this.createdAt,
    this.subject,
  });

  final String id;
  final AuditActionType actionType;
  final String adminId;
  final String adminName;
  final String reason;
  final DateTime? createdAt;
  final Map<String, dynamic> beforeValues;
  final Map<String, dynamic> afterValues;
  final String? subject;
}
