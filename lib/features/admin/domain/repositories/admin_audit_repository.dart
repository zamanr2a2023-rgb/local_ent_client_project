import '../entities/audit_entry.dart';
import '../entities/audit_query.dart';

abstract class AdminAuditRepository {
  Stream<List<AuditEntry>> watchAuditEntries(AuditQuery query);
}
