import '../entities/audit_log_entry.dart';

abstract class AuditRepository {
  Stream<List<AuditLogEntry>> watchAuditLog();

  Future<void> appendEntry(AuditLogEntry entry);
}
