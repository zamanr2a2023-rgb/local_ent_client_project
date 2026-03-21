import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/sort_order.dart';
import '../../domain/entities/audit_date_range.dart';
import '../../domain/entities/audit_query.dart';
import '../../domain/entities/audit_entry.dart';
import '../../domain/entities/audit_action_type.dart';
import '../../domain/entities/audit_subject_identity.dart';
import '../../application/providers/admin_audit_domain_providers.dart';
import 'audit_admin_identity_cache_controller.dart';
import 'audit_subject_identity_cache_controller.dart';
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
    final results = await Future.wait([
      ref
          .read(auditAdminIdentityCacheProvider.notifier)
          .resolveMissing(
            entries
                .where((entry) => entry.adminEmail == null)
                .map((entry) => entry.adminId),
          ),
      ref
          .read(auditSubjectIdentityCacheProvider.notifier)
          .resolveMissing(
            entries
                .where(_requiresSubjectIdentityEnrichment)
                .map((entry) => entry.subject ?? ''),
          ),
    ]);
    final resolvedEmails = results[0] as Map<String, String>;
    final resolvedSubjects = results[1] as Map<String, AuditSubjectIdentity>;
    final enriched = entries
        .map((entry) {
          final resolvedEmail = resolvedEmails[entry.adminId];
          final resolvedSubject = resolvedSubjects[entry.subject];
          final hasSubjectUpdate =
              resolvedSubject != null &&
              (resolvedSubject.displayName != entry.subjectDisplayName ||
                  resolvedSubject.email != entry.subjectEmail);
          final hasAdminEmailUpdate =
              resolvedEmail != null && resolvedEmail != entry.adminEmail;
          if (!hasAdminEmailUpdate && !hasSubjectUpdate) {
            return entry;
          }
          return entry.copyWith(
            adminEmail: hasAdminEmailUpdate ? resolvedEmail : null,
            subjectDisplayName: hasSubjectUpdate
                ? resolvedSubject.displayName
                : null,
            subjectEmail: hasSubjectUpdate ? resolvedSubject.email : null,
          );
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

bool _requiresSubjectIdentityEnrichment(AuditEntry entry) {
  final subject = entry.subject?.trim() ?? '';
  if (subject.isEmpty) {
    return false;
  }
  if (entry.subjectDisplayName != null || entry.subjectEmail != null) {
    return false;
  }
  return entry.actionType == AuditActionType.balanceAdjustment;
}

DateTime _endOfDay(DateTime value) {
  return DateTime(value.year, value.month, value.day, 23, 59, 59, 999);
}
