import '../entities/audit_subject_identity.dart';
import '../repositories/admin_audit_repository.dart';

class ResolveAuditSubjectIdentities {
  const ResolveAuditSubjectIdentities(this._repository);

  final AdminAuditRepository _repository;

  Future<Map<String, AuditSubjectIdentity>> call(Iterable<String> userIds) {
    return _repository.resolveSubjectIdentities(userIds);
  }
}
