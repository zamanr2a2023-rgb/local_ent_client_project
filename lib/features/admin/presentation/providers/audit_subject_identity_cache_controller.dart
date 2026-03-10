import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/admin_audit_domain_providers.dart';
import '../../domain/entities/audit_subject_identity.dart';
import '../../domain/usecases/resolve_audit_subject_identities.dart';

final auditSubjectIdentityCacheProvider =
    StateNotifierProvider<
      AuditSubjectIdentityCacheController,
      Map<String, AuditSubjectIdentity>
    >(
      (ref) {
        return AuditSubjectIdentityCacheController(
          ref.watch(resolveAuditSubjectIdentitiesProvider),
        );
      },
    );

class AuditSubjectIdentityCacheController
    extends StateNotifier<Map<String, AuditSubjectIdentity>> {
  AuditSubjectIdentityCacheController(this._resolveAuditSubjectIdentities)
    : super(const <String, AuditSubjectIdentity>{});

  final ResolveAuditSubjectIdentities _resolveAuditSubjectIdentities;
  final Set<String> _knownIds = <String>{};

  Future<Map<String, AuditSubjectIdentity>> resolveMissing(
    Iterable<String> userIds,
  ) async {
    final missingIds = userIds
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty && !_knownIds.contains(value))
        .toSet()
        .toList(growable: false);
    if (missingIds.isEmpty) {
      return state;
    }
    developer.log(
      'A resolver cache de identidades de alvo da auditoria para '
      '${missingIds.length} IDs.',
      name: 'AuditSubjectIdentityCacheController',
    );
    for (final chunk in _chunkIds(missingIds)) {
      try {
        final resolved = await _resolveAuditSubjectIdentities(chunk);
        _knownIds.addAll(chunk);
        if (resolved.isEmpty) {
          continue;
        }
        state = <String, AuditSubjectIdentity>{
          ...state,
          ...resolved,
        };
      } catch (error, stackTrace) {
        developer.log(
          'CRITICAL: falha a resolver identidades de alvo da auditoria '
          'em cache.',
          name: 'AuditSubjectIdentityCacheController',
          level: 1000,
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
    return state;
  }

  Iterable<List<String>> _chunkIds(List<String> values) sync* {
    for (var index = 0; index < values.length; index += 100) {
      final nextIndex = index + 100;
      yield values.sublist(
        index,
        nextIndex > values.length ? values.length : nextIndex,
      );
    }
  }
}
