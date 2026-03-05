import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/sort_order.dart';
import '../../domain/entities/audit_date_range.dart';
import '../../domain/entities/audit_query.dart';
import '../../domain/entities/audit_entry.dart';
import '../../application/providers/admin_audit_domain_providers.dart';
import 'admin_audit_filter_controller.dart';

final adminAuditEntriesProvider = StreamProvider<List<AuditEntry>>((ref) {
  final filter = ref.watch(adminAuditFilterProvider);
  final query = AuditQuery(
    dateRange: AuditDateRange(
      start: filter.dateRange.start,
      end: _endOfDay(filter.dateRange.end),
    ),
    actionType: filter.actionType,
    adminUserId: filter.adminUserId.trim().isEmpty
        ? null
        : filter.adminUserId.trim(),
    sortOrder: filter.sortOrder,
  );
  return ref.watch(watchAuditEntriesProvider)(query).map((entries) {
    final sorted = List<AuditEntry>.from(entries)
      ..sort((a, b) {
        final left = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final right = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final comparison = left.compareTo(right);
        return query.sortOrder == SortOrder.ascending
            ? comparison
            : -comparison;
      });
    return sorted;
  });
});

DateTime _endOfDay(DateTime value) {
  return DateTime(value.year, value.month, value.day, 23, 59, 59, 999);
}
