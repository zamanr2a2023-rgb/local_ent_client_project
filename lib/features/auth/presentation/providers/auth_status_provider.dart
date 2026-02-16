import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/auth_status.dart';
import '../../application/providers/auth_domain_providers.dart';

final authStatusProvider = StreamProvider<AuthStatus>((ref) {
  developer.log(
    'A obter estado de autenticação.',
    name: 'AuthStatusProvider',
  );
  return ref.watch(watchAuthStatusProvider)();
});
