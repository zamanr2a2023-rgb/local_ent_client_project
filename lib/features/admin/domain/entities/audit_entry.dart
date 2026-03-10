import 'audit_action_type.dart';

class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.actionType,
    required this.adminId,
    required this.adminName,
    this.adminEmail,
    required this.reason,
    required this.beforeValues,
    required this.afterValues,
    this.createdAt,
    this.subject,
    this.subjectDisplayName,
    this.subjectEmail,
  });

  final String id;
  final AuditActionType actionType;
  final String adminId;
  final String adminName;
  final String? adminEmail;
  final String reason;
  final DateTime? createdAt;
  final Map<String, dynamic> beforeValues;
  final Map<String, dynamic> afterValues;
  final String? subject;
  final String? subjectDisplayName;
  final String? subjectEmail;

  String get adminIdentity {
    final normalizedEmail = _normalize(adminEmail);
    if (normalizedEmail != null) {
      return normalizedEmail;
    }
    final normalizedName = _normalize(adminName);
    if (normalizedName != null) {
      return normalizedName;
    }
    return adminId;
  }

  AuditEntry copyWith({
    String? adminEmail,
    bool clearAdminEmail = false,
    String? subjectDisplayName,
    bool clearSubjectDisplayName = false,
    String? subjectEmail,
    bool clearSubjectEmail = false,
  }) {
    return AuditEntry(
      id: id,
      actionType: actionType,
      adminId: adminId,
      adminName: adminName,
      adminEmail: clearAdminEmail ? null : adminEmail ?? this.adminEmail,
      reason: reason,
      beforeValues: beforeValues,
      afterValues: afterValues,
      createdAt: createdAt,
      subject: subject,
      subjectDisplayName: clearSubjectDisplayName
          ? null
          : subjectDisplayName ?? this.subjectDisplayName,
      subjectEmail: clearSubjectEmail
          ? null
          : subjectEmail ?? this.subjectEmail,
    );
  }

  static String? _normalize(String? value) {
    final normalized = value?.trim();
    if (normalized == null || normalized.isEmpty) {
      return null;
    }
    return normalized;
  }
}
