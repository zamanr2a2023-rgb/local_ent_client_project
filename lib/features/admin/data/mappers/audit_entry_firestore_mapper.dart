import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/audit_action_type.dart';
import '../../domain/entities/audit_entry.dart';
import '../../domain/entities/audit_entry_draft.dart';

class AuditEntryFirestoreMapper {
  const AuditEntryFirestoreMapper();

  AuditEntry fromJson(Map<String, dynamic> json, String id) {
    final adminId = json['adminId'] as String? ?? '';
    return AuditEntry(
      id: id,
      actionType: _mapActionType(json['actionType'] as String?),
      adminId: adminId,
      adminName:
          json['adminName'] as String? ??
          json['adminEmail'] as String? ??
          adminId,
      reason: json['reason'] as String? ?? '',
      createdAt: _mapTimestamp(json['createdAt']),
      beforeValues: _mapValues(json['before']),
      afterValues: _mapValues(json['after']),
      subject: json['subject'] as String? ?? json['target'] as String?,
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
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  Map<String, dynamic> toCreateJson(AuditEntryDraft draft) {
    return {
      'actionType': toWireValue(draft.actionType),
      'adminId': draft.adminId,
      'adminName': draft.adminName,
      'reason': draft.reason,
      'before': draft.beforeValues,
      'after': draft.afterValues,
      if (draft.subject != null) 'subject': draft.subject,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
