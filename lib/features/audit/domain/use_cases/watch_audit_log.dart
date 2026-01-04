import 'dart:developer';

import '../entities/audit_log_entry.dart';
import '../repositories/audit_repository.dart';

class WatchAuditLogUseCase {
  WatchAuditLogUseCase(this._repository);

  final AuditRepository _repository;

  Stream<List<AuditLogEntry>> execute() {
    log('Audit log watch started.', name: 'WatchAuditLogUseCase');
    return _repository.watchAuditLog();
  }
}
