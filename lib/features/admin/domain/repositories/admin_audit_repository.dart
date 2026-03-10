import '../entities/audit_entry.dart';
import '../entities/audit_entry_draft.dart';
import '../entities/audit_query.dart';

abstract class AdminAuditRepository {
  Stream<List<AuditEntry>> watchAuditEntries(AuditQuery query);

  Future<void> createAuditEntry(AuditEntryDraft entry);

  Future<Map<String, String>> resolveAdminEmails(Iterable<String> adminIds);
}
