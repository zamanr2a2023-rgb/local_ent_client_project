import 'package:flutter/material.dart';

import '../../../../core/domain/entities/sort_order.dart';
import '../../domain/entities/audit_action_type.dart';

class AdminAuditFilterState {
  const AdminAuditFilterState({
    required this.dateRange,
    required this.actionType,
    required this.adminIdentityQuery,
    required this.sortOrder,
  });

  final DateTimeRange dateRange;
  final AuditActionType? actionType;
  final String adminIdentityQuery;
  final SortOrder sortOrder;

  bool get hasActiveFilters {
    final defaultStart = DateTime.now().subtract(const Duration(days: 30));
    final defaultEnd = DateTime.now();
    return !DateUtils.isSameDay(dateRange.start, defaultStart) ||
        !DateUtils.isSameDay(dateRange.end, defaultEnd) ||
        actionType != null ||
        adminIdentityQuery.trim().isNotEmpty ||
        sortOrder != SortOrder.descending;
  }

  AdminAuditFilterState copyWith({
    DateTimeRange? dateRange,
    AuditActionType? actionType,
    String? adminIdentityQuery,
    SortOrder? sortOrder,
    bool clearActionType = false,
  }) {
    return AdminAuditFilterState(
      dateRange: dateRange ?? this.dateRange,
      actionType: clearActionType ? null : actionType ?? this.actionType,
      adminIdentityQuery: adminIdentityQuery ?? this.adminIdentityQuery,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
