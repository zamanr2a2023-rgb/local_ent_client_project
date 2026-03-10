import '../repositories/admin_audit_repository.dart';

class ResolveAuditAdminEmails {
  const ResolveAuditAdminEmails(this._repository);

  final AdminAuditRepository _repository;

  Future<Map<String, String>> call(Iterable<String> adminIds) {
    return _repository.resolveAdminEmails(adminIds);
  }
}
