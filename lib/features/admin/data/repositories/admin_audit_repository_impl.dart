import 'dart:developer' as developer;

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/functions_service.dart';
import '../../domain/entities/audit_query.dart';
import '../../domain/entities/audit_entry.dart';
import '../../domain/entities/audit_entry_draft.dart';
import '../../domain/entities/audit_subject_identity.dart';
import '../../domain/repositories/admin_audit_repository.dart';
import '../mappers/audit_entry_firestore_mapper.dart';

class AdminAuditRepositoryImpl implements AdminAuditRepository {
  AdminAuditRepositoryImpl(
    this._firestoreService,
    this._functionsService,
    this._auditEntryMapper,
  );

  final FirestoreService _firestoreService;
  final FunctionsService _functionsService;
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

  @override
  Future<Map<String, String>> resolveAdminEmails(
    Iterable<String> adminIds,
  ) async {
    final normalizedIds = adminIds
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (normalizedIds.isEmpty) {
      return const <String, String>{};
    }
    developer.log(
      'A resolver emails de auditoria para ${normalizedIds.length} utilizadores.',
      name: 'AdminAuditRepositoryImpl',
    );
    final response = await _functionsService.call<Map<String, dynamic>>(
      name: 'resolveAuditAdminEmails',
      parameters: <String, dynamic>{
        'adminIds': normalizedIds,
      },
    );
    final rawEmails = response?['emails'];
    if (rawEmails is! Map) {
      developer.log(
        'CRITICAL: callable resolveAuditAdminEmails devolveu payload inválido.',
        name: 'AdminAuditRepositoryImpl',
        level: 1000,
      );
      return const <String, String>{};
    }
    final resolved = <String, String>{};
    for (final entry in rawEmails.entries) {
      final key = entry.key.toString().trim();
      final value = entry.value?.toString().trim() ?? '';
      if (key.isEmpty || value.isEmpty) {
        continue;
      }
      resolved[key] = value;
    }
    developer.log(
      'Emails de auditoria resolvidos: ${resolved.length}/${normalizedIds.length}.',
      name: 'AdminAuditRepositoryImpl',
    );
    return resolved;
  }

  @override
  Future<Map<String, AuditSubjectIdentity>> resolveSubjectIdentities(
    Iterable<String> userIds,
  ) async {
    final normalizedIds = userIds
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (normalizedIds.isEmpty) {
      return const <String, AuditSubjectIdentity>{};
    }
    developer.log(
      'A resolver identidades de alvo da auditoria para '
      '${normalizedIds.length} utilizadores.',
      name: 'AdminAuditRepositoryImpl',
    );
    final response = await _functionsService.call<Map<String, dynamic>>(
      name: 'resolveAuditSubjectIdentities',
      parameters: <String, dynamic>{
        'userIds': normalizedIds,
      },
    );
    final rawIdentities = response?['identities'];
    if (rawIdentities is! Map) {
      developer.log(
        'CRITICAL: callable resolveAuditSubjectIdentities devolveu payload '
        'inválido.',
        name: 'AdminAuditRepositoryImpl',
        level: 1000,
      );
      return const <String, AuditSubjectIdentity>{};
    }
    final resolved = <String, AuditSubjectIdentity>{};
    for (final entry in rawIdentities.entries) {
      final key = entry.key.toString().trim();
      if (key.isEmpty || entry.value is! Map) {
        continue;
      }
      final rawIdentity = Map<String, dynamic>.from(entry.value as Map);
      final identity = AuditSubjectIdentity(
        displayName: _normalizeText(rawIdentity['displayName']?.toString()),
        email: _normalizeText(rawIdentity['email']?.toString()),
      );
      if (identity.isEmpty) {
        continue;
      }
      resolved[key] = identity;
    }
    developer.log(
      'Identidades de alvo da auditoria resolvidas: '
      '${resolved.length}/${normalizedIds.length}.',
      name: 'AdminAuditRepositoryImpl',
    );
    return resolved;
  }

  String? _normalizeText(String? value) {
    final normalized = value?.trim();
    if (normalized == null || normalized.isEmpty) {
      return null;
    }
    return normalized;
  }
}
