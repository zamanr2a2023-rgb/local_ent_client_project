import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/admin_audit_repository.dart';
import '../../domain/usecases/resolve_audit_admin_emails.dart';
import '../../domain/usecases/resolve_audit_subject_identities.dart';
import '../../domain/usecases/watch_audit_entries.dart';

final adminAuditRepositoryProvider = Provider<AdminAuditRepository>((ref) {
  throw UnimplementedError('AdminAuditRepository deve ser fornecido.');
});

final watchAuditEntriesProvider = Provider<WatchAuditEntries>((ref) {
  return WatchAuditEntries(ref.watch(adminAuditRepositoryProvider));
});

final resolveAuditAdminEmailsProvider = Provider<ResolveAuditAdminEmails>((
  ref,
) {
  return ResolveAuditAdminEmails(ref.watch(adminAuditRepositoryProvider));
});

final resolveAuditSubjectIdentitiesProvider =
    Provider<ResolveAuditSubjectIdentities>((ref) {
      return ResolveAuditSubjectIdentities(
        ref.watch(adminAuditRepositoryProvider),
      );
    });
