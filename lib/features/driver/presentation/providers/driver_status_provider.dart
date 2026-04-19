import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../domain/entities/driver_status.dart';
import '../../application/providers/driver_domain_providers.dart';

final driverStatusProvider = FutureProvider<DriverStatus>((ref) async {
  developer.log(
    'A obter estado do motorista.',
    name: 'DriverStatusProvider',
  );
  final driverId = ref.watch(getCurrentUserIdProvider)();
  if (driverId == null || driverId.isEmpty) {
    return const DriverStatus(isAvailable: false);
  }
  final status = await ref.watch(getDriverStatusForDriverProvider)(driverId);
  return status ?? const DriverStatus(isAvailable: false);
});
