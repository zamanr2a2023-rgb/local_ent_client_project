import 'dart:developer' as developer;

import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/audit_query.dart';
import '../../domain/entities/audit_entry.dart';
import '../../domain/entities/audit_entry_draft.dart';
import '../../domain/repositories/admin_audit_repository.dart';
import '../mappers/audit_entry_firestore_mapper.dart';

class AdminAuditRepositoryImpl implements AdminAuditRepository {
  AdminAuditRepositoryImpl(
    this._firestoreService,
    this._auditEntryMapper,
  );

  final FirestoreService _firestoreService;
  final AuditEntryFirestoreMapper _auditEntryMapper;

  @override
  Stream<List<AuditEntry>> watchAuditEntries(AuditQuery query) {
    developer.log(
      'A observar auditoria administrativa.',
      name: 'AdminAuditRepositoryImpl',
    );
    return _firestoreService.streamCollection(
      path: 'audit',
      queryBuilder: (collection) {
        var firestoreQuery = collection.orderBy(
          'createdAt',
          descending: true,
        );
        firestoreQuery = firestoreQuery
            .where('createdAt', isGreaterThanOrEqualTo: query.dateRange.start)
            .where('createdAt', isLessThanOrEqualTo: query.dateRange.end);
        if (query.actionType != null) {
          firestoreQuery = firestoreQuery.where(
            'actionType',
            isEqualTo: _auditEntryMapper.toWireValue(query.actionType!),
          );
        }
        final adminId = query.adminUserId;
        if (adminId != null && adminId.isNotEmpty) {
          firestoreQuery = firestoreQuery.where(
            'adminId',
            isEqualTo: adminId,
          );
        }
        return firestoreQuery;
      },
      fromFirestore: _auditEntryMapper.fromJson,
    );
  }

  @override
  Future<void> createAuditEntry(AuditEntryDraft entry) {
    final auditId = _firestoreService.generateDocumentId('audit');
    developer.log(
      'A criar registo de auditoria $auditId.',
      name: 'AdminAuditRepositoryImpl',
    );
    return _firestoreService.setDocument(
      path: 'audit/$auditId',
      value: entry,
      toFirestore: _auditEntryMapper.toCreateJson,
    );
  }
}
