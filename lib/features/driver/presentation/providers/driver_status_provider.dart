import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/driver_status.dart';
import '../../application/providers/driver_domain_providers.dart';

final driverStatusProvider = FutureProvider<DriverStatus>((ref) {
  developer.log(
    'A obter estado do motorista.',
    name: 'DriverStatusProvider',
  );
  return ref.watch(getDriverStatusProvider)();
});
