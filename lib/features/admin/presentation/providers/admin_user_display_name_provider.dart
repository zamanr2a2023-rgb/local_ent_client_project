import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/admin_audit_domain_providers.dart';

final adminUserDisplayNameProvider = FutureProvider.autoDispose
    .family<String?, String>((ref, userId) async {
      final normalizedUserId = userId.trim();
      if (normalizedUserId.isEmpty) {
        return null;
      }

      final identities = await ref.read(resolveAuditSubjectIdentitiesProvider)(
        <String>[
          normalizedUserId,
        ],
      );
      final identity = identities[normalizedUserId];
      final displayName = identity?.displayName?.trim();
      if (displayName != null && displayName.isNotEmpty) {
        return displayName;
      }
      final email = identity?.email?.trim();
      if (email != null && email.isNotEmpty) {
        return email;
      }

      developer.log(
        'Sem identidade legível para utilizador admin $normalizedUserId.',
        name: 'AdminUserDisplayNameProvider',
      );
      return null;
    });
