import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/admin_status.dart';
import '../../application/providers/admin_domain_providers.dart';

final adminStatusProvider = FutureProvider<AdminStatus>((ref) {
  developer.log(
    'A obter estado de administração.',
    name: 'AdminStatusProvider',
  );
  return ref.watch(getAdminStatusProvider)();
});
