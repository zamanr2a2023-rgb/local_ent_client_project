import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/domain/entities/trip_event.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';

final clientTripEventsProvider = FutureProvider.autoDispose
    .family<List<TripEvent>, String>(
      (ref, tripId) async {
        developer.log(
          'A carregar eventos da viagem $tripId.',
          name: 'ClientTripEventsProvider',
        );
        final getTripEvents = ref.watch(getTripEventsProvider);
        return getTripEvents(tripId: tripId);
      },
    );
