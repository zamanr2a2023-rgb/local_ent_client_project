import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/entities/trip.dart';

final clientPostChargeExtensionTripProvider = StreamProvider<Trip?>((ref) {
  final getCurrentUserId = ref.watch(getCurrentUserIdProvider);
  final clientId = getCurrentUserId();
  if (clientId == null || clientId.isEmpty) {
    developer.log(
      'Sem clientId para observar extensão pós-cobrança.',
      name: 'ClientPostChargeExtensionTripProvider',
    );
    return Stream<Trip?>.value(null);
  }
  developer.log(
    'A observar extensão pós-cobrança do cliente $clientId.',
    name: 'ClientPostChargeExtensionTripProvider',
  );
  return ref.watch(watchActivePostChargeExtensionForClientProvider)(clientId);
});
