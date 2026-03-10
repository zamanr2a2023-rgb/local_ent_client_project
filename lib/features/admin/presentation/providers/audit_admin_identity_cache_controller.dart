import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/admin_audit_domain_providers.dart';
import '../../domain/usecases/resolve_audit_admin_emails.dart';

final auditAdminIdentityCacheProvider =
    StateNotifierProvider<
      AuditAdminIdentityCacheController,
      Map<String, String>
    >(
      (ref) {
        return AuditAdminIdentityCacheController(
          ref.watch(resolveAuditAdminEmailsProvider),
        );
      },
    );

class AuditAdminIdentityCacheController
    extends StateNotifier<Map<String, String>> {
  AuditAdminIdentityCacheController(this._resolveAuditAdminEmails)
    : super(const <String, String>{});

  final ResolveAuditAdminEmails _resolveAuditAdminEmails;

  Future<Map<String, String>> resolveMissing(Iterable<String> adminIds) async {
    final missingIds = adminIds
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty && !state.containsKey(value))
        .toSet()
        .toList(growable: false);
    if (missingIds.isEmpty) {
      return state;
    }
    developer.log(
      'A resolver cache de emails de auditoria para ${missingIds.length} IDs.',
      name: 'AuditAdminIdentityCacheController',
    );
    try {
      final resolved = await _resolveAuditAdminEmails(missingIds);
      if (resolved.isEmpty) {
        return state;
      }
      state = <String, String>{
        ...state,
        ...resolved,
      };
      return state;
    } catch (error, stackTrace) {
      developer.log(
        'CRITICAL: falha a resolver emails de auditoria em cache.',
        name: 'AuditAdminIdentityCacheController',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
      return state;
    }
  }
}
