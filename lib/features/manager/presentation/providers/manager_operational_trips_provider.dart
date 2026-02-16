import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/domain/entities/trip.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';

final managerOperationalTripsProvider = FutureProvider.autoDispose<List<Trip>>((
  ref,
) async {
  developer.log(
    'A carregar lista operacional para manager.',
    name: 'ManagerOperationalTripsProvider',
  );
  return ref.watch(getOperationalTripsProvider)();
});

final managerTripByIdProvider = StreamProvider.autoDispose
    .family<Trip?, String>((ref, tripId) {
      developer.log(
        'A observar viagem operacional $tripId.',
        name: 'ManagerOperationalTripsProvider',
      );
      return ref.watch(watchTripByIdProvider)(tripId);
    });
