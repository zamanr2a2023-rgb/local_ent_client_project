import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/providers/auth_domain_providers.dart';
import '../../domain/entities/balance.dart';
import '../../domain/providers/client_domain_providers.dart';

final clientBalanceProvider = StreamProvider<Balance?>((ref) {
  developer.log(
    'A carregar saldo do cliente.',
    name: 'ClientBalanceProvider',
  );
  final clientId = ref.watch(getCurrentUserIdProvider)();
  if (clientId == null || clientId.isEmpty) {
    developer.log(
      'Utilizador autenticado indisponível para saldo.',
      name: 'ClientBalanceProvider',
    );
    return Stream.error(StateError('Utilizador não autenticado.'));
  }
  return ref.watch(watchClientBalanceProvider)(clientId);
});
