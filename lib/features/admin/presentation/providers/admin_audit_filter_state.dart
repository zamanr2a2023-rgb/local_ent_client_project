import 'package:flutter/material.dart';

import '../../../../core/domain/entities/sort_order.dart';
import '../../domain/entities/audit_action_type.dart';

class AdminAuditFilterState {
  const AdminAuditFilterState({
    required this.dateRange,
    required this.actionType,
    required this.adminUserId,
    required this.sortOrder,
  });

  final DateTimeRange dateRange;
  final AuditActionType? actionType;
  final String adminUserId;
  final SortOrder sortOrder;

  AdminAuditFilterState copyWith({
    DateTimeRange? dateRange,
    AuditActionType? actionType,
    String? adminUserId,
    SortOrder? sortOrder,
    bool clearActionType = false,
  }) {
    return AdminAuditFilterState(
      dateRange: dateRange ?? this.dateRange,
      actionType: clearActionType ? null : actionType ?? this.actionType,
      adminUserId: adminUserId ?? this.adminUserId,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
