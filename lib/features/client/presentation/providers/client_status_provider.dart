import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/client_status.dart';
import '../../application/providers/client_domain_providers.dart';

final clientStatusProvider = FutureProvider<ClientStatus>((ref) {
  developer.log(
    'A obter estado de cliente.',
    name: 'ClientStatusProvider',
  );
  return ref.watch(getClientStatusProvider)();
});
