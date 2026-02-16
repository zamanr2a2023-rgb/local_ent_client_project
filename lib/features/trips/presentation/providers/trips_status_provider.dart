import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/trips_status.dart';
import '../../application/providers/trips_domain_providers.dart';

final tripsStatusProvider = FutureProvider<TripsStatus>((ref) {
  developer.log(
    'A obter estado de viagens.',
    name: 'TripsStatusProvider',
  );
  return ref.watch(getTripsStatusProvider)();
});
