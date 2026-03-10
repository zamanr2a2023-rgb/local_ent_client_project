import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/sort_order.dart';
import '../../domain/entities/audit_date_range.dart';
import '../../domain/entities/audit_query.dart';
import '../../domain/entities/audit_entry.dart';
import '../../application/providers/admin_audit_domain_providers.dart';
import 'audit_admin_identity_cache_controller.dart';
import 'admin_audit_filter_controller.dart';

final adminAuditEntriesProvider = StreamProvider<List<AuditEntry>>((ref) {
  final filter = ref.watch(adminAuditFilterProvider);
  final query = AuditQuery(
    dateRange: AuditDateRange(
      start: filter.dateRange.start,
      end: _endOfDay(filter.dateRange.end),
    ),
    actionType: filter.actionType,
    sortOrder: filter.sortOrder,
  );
  return ref.watch(watchAuditEntriesProvider)(query).asyncMap((entries) async {
    final resolvedEmails = await ref
        .read(auditAdminIdentityCacheProvider.notifier)
        .resolveMissing(
          entries
              .where((entry) => entry.adminEmail == null)
              .map((entry) => entry.adminId),
        );
    final enriched = entries
        .map((entry) {
          final resolvedEmail = resolvedEmails[entry.adminId];
          if (resolvedEmail == null || resolvedEmail == entry.adminEmail) {
            return entry;
          }
          return entry.copyWith(adminEmail: resolvedEmail);
        })
        .toList(growable: false);
    final identityQuery = filter.adminIdentityQuery.trim().toLowerCase();
    final filtered = identityQuery.isEmpty
        ? enriched
        : enriched
              .where((entry) {
                final candidates = <String>[
                  entry.adminIdentity,
                  entry.adminId,
                ];
                return candidates.any(
                  (value) => value.trim().toLowerCase().contains(identityQuery),
                );
              })
              .toList(growable: false);
    final sorted = List<AuditEntry>.from(filtered)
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
