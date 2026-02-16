import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/presentation/providers/auth_status_provider.dart';
import '../../domain/entities/balance.dart';
import '../../application/providers/client_domain_providers.dart';

final clientBalanceProvider = StreamProvider<Balance?>((ref) {
  developer.log(
    'A carregar saldo do cliente.',
    name: 'ClientBalanceProvider',
  );
  final authStatus = ref.watch(authStatusProvider);
  return authStatus.when(
    data: (status) {
      if (!status.isAvailable) {
        developer.log(
          'Estado de autenticação indisponível para saldo.',
          name: 'ClientBalanceProvider',
        );
        return Stream.value(null);
      }
      final clientId = ref.watch(getCurrentUserIdProvider)();
      if (clientId == null || clientId.isEmpty) {
        developer.log(
          'Identificador de utilizador indisponível para saldo.',
          name: 'ClientBalanceProvider',
        );
        return Stream.value(null);
      }
      return ref.watch(watchClientBalanceProvider)(clientId);
    },
    loading: () => const Stream<Balance?>.empty(),
    error: (error, _) {
      developer.log(
        'Falha ao obter estado de autenticação para saldo: $error',
        name: 'ClientBalanceProvider',
      );
      return Stream.value(null);
    },
  );
});
