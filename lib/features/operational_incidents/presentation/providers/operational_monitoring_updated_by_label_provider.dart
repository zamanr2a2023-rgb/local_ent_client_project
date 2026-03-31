import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../admin/application/providers/admin_audit_domain_providers.dart';

final operationalMonitoringUpdatedByLabelProvider = FutureProvider.autoDispose
    .family<String?, String>((ref, rawValue) async {
      final normalizedValue = rawValue.trim();
      if (normalizedValue.isEmpty) {
        return null;
      }
      if (_looksLikeEmail(normalizedValue)) {
        return normalizedValue;
      }

      final identities = await ref.read(resolveAuditSubjectIdentitiesProvider)(
        <String>[normalizedValue],
      );
      final email = identities[normalizedValue]?.email?.trim();
      if (email != null && email.isNotEmpty) {
        return email;
      }

      developer.log(
        'Sem email resolvido para configuração operacional $normalizedValue. A usar identificador original.',
        name: 'OperationalMonitoringUpdatedByLabelProvider',
      );
      return normalizedValue;
    });

bool _looksLikeEmail(String value) {
  return value.contains('@');
}
