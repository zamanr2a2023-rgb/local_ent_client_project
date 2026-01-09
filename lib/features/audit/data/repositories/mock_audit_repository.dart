import 'dart:developer';

import '../../domain/entities/audit_log_entry.dart';
import '../../domain/repositories/audit_repository.dart';
import '../../../shared/data/mock_data_store.dart';

class MockAuditRepository implements AuditRepository {
  MockAuditRepository(this._store);

  final MockDataStore _store;

  @override
  Stream<List<AuditLogEntry>> watchAuditLog() {
    log('Audit log watch started.', name: 'MockAuditRepository');
    return _store.watchAuditLog();
  }

  @override
  Future<void> appendEntry(AuditLogEntry entry) async {
    log('Appending audit entry ${entry.action}.', name: 'MockAuditRepository');
    _store.appendAuditLog(entry);
  }
}
