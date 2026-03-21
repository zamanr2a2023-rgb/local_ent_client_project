import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/audit_action_type.dart';
import '../../domain/entities/audit_entry.dart';
import '../../domain/entities/audit_entry_draft.dart';

class AuditEntryFirestoreMapper {
  const AuditEntryFirestoreMapper();

  AuditEntry fromJson(Map<String, dynamic> json, String id) {
    final adminId = _normalizeText(json['adminId'] as String?) ?? '';
    final adminName = _normalizeText(json['adminName'] as String?);
    final adminEmail = _normalizeText(json['adminEmail'] as String?);
    final subjectDisplayName = _normalizeText(
      json['subjectDisplayName'] as String?,
    );
    final subjectEmail = _normalizeText(json['subjectEmail'] as String?);
    return AuditEntry(
      id: id,
      actionType: _mapActionType(json['actionType'] as String?),
      adminId: adminId,
      adminName: adminName ?? adminId,
      adminEmail: adminEmail,
      reason: json['reason'] as String? ?? '',
      createdAt: _mapTimestamp(json['createdAt']),
      beforeValues: _mapValues(json['before']),
      afterValues: _mapValues(json['after']),
      subject: _normalizeText(
        json['subject'] as String? ?? json['target'] as String?,
      ),
      subjectDisplayName: subjectDisplayName,
      subjectEmail: subjectEmail,
    );
  }

  String toWireValue(AuditActionType type) {
    switch (type) {
      case AuditActionType.balanceAdjustment:
        return 'balance_adjustment';
      case AuditActionType.tariffEdit:
        return 'tariff_edit';
      case AuditActionType.tripSurcharge:
        return 'trip_surcharge';
    }
  }

  AuditActionType _mapActionType(String? raw) {
    switch (raw) {
      case 'balance_adjustment':
        return AuditActionType.balanceAdjustment;
      case 'tariff_edit':
        return AuditActionType.tariffEdit;
      case 'trip_surcharge':
        return AuditActionType.tripSurcharge;
    }
    return AuditActionType.balanceAdjustment;
  }

  Map<String, dynamic> _mapValues(Object? raw) {
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return <String, dynamic>{};
  }

  DateTime? _mapTimestamp(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }

  Map<String, dynamic> toCreateJson(AuditEntryDraft draft) {
    final adminName = _normalizeText(draft.adminName);
    final adminEmail = _normalizeText(draft.adminEmail);
    final subjectDisplayName = _normalizeText(draft.subjectDisplayName);
    final subjectEmail = _normalizeText(draft.subjectEmail);
    return {
      'actionType': toWireValue(draft.actionType),
      'adminId': draft.adminId,
      if (adminName != null) 'adminName': adminName,
      if (adminEmail != null) 'adminEmail': adminEmail,
      'reason': draft.reason,
      'before': draft.beforeValues,
      'after': draft.afterValues,
      if (draft.subject != null) 'subject': draft.subject,
      if (subjectDisplayName != null) 'subjectDisplayName': subjectDisplayName,
      if (subjectEmail != null) 'subjectEmail': subjectEmail,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  String? _normalizeText(String? value) {
    final normalized = value?.trim();
    if (normalized == null || normalized.isEmpty) {
      return null;
    }
    return normalized;
  }
}
