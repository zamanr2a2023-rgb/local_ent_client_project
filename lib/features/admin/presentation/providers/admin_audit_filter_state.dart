import 'package:flutter/material.dart';

import '../../domain/entities/audit_action_type.dart';

class AdminAuditFilterState {
  const AdminAuditFilterState({
    required this.dateRange,
    required this.actionType,
    required this.adminUserId,
  });

  final DateTimeRange dateRange;
  final AuditActionType? actionType;
  final String adminUserId;

  AdminAuditFilterState copyWith({
    DateTimeRange? dateRange,
    AuditActionType? actionType,
    String? adminUserId,
    bool clearActionType = false,
  }) {
    return AdminAuditFilterState(
      dateRange: dateRange ?? this.dateRange,
      actionType: clearActionType ? null : actionType ?? this.actionType,
      adminUserId: adminUserId ?? this.adminUserId,
    );
  }
}
