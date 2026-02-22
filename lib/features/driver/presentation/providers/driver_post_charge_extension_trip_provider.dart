import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/entities/trip.dart';

final driverPostChargeExtensionTripProvider = StreamProvider<Trip?>((ref) {
  final getCurrentUserId = ref.watch(getCurrentUserIdProvider);
  final driverId = getCurrentUserId();
  if (driverId == null || driverId.isEmpty) {
    developer.log(
      'Sem driverId para observar extensão pós-cobrança.',
      name: 'DriverPostChargeExtensionTripProvider',
    );
    return Stream<Trip?>.value(null);
  }
  developer.log(
    'A observar extensão pós-cobrança do motorista $driverId.',
    name: 'DriverPostChargeExtensionTripProvider',
  );
  return ref.watch(watchActivePostChargeExtensionForDriverProvider)(driverId);
});
