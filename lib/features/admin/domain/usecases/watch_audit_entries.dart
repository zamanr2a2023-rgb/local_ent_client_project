import '../entities/audit_entry.dart';
import '../entities/audit_query.dart';
import '../repositories/admin_audit_repository.dart';

class WatchAuditEntries {
  WatchAuditEntries(this._repository);

  final AdminAuditRepository _repository;

  Stream<List<AuditEntry>> call(AuditQuery query) {
    return _repository.watchAuditEntries(query);
  }
}
