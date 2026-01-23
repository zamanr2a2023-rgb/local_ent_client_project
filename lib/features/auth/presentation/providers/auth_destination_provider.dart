import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/auth_destination.dart';
import '../../domain/providers/auth_domain_providers.dart';

final authDestinationProvider = FutureProvider<AuthDestination>((ref) {
  developer.log(
    'A resolver destino de navegação após autenticação.',
    name: 'AuthDestinationProvider',
  );
  return ref.watch(resolveAuthDestinationProvider)();
});
