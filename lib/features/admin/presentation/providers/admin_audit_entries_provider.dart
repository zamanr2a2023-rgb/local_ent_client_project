import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  );
  return ref.watch(watchAuditEntriesProvider)(query);
});

DateTime _endOfDay(DateTime value) {
  return DateTime(value.year, value.month, value.day, 23, 59, 59, 999);
}
