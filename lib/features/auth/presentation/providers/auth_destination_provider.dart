import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/auth_destination.dart';
import '../../domain/providers/auth_domain_providers.dart';
import 'auth_status_provider.dart';

final authDestinationProvider = StreamProvider<AuthDestination>((ref) {
  final deriveDestination = ref.watch(deriveAuthDestinationProvider);
  developer.log(
    'A acompanhar destino de navegação após autenticação.',
    name: 'AuthDestinationProvider',
  );
  return ref.watch(authStatusProvider.stream).map((status) {
    final destination = deriveDestination(status);
    developer.log(
      'Destino derivado do estado de autenticação: ${destination.name}.',
      name: 'AuthDestinationProvider',
    );
    return destination;
  });
});
