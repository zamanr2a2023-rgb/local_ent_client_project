import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/domain/entities/trip.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';

final clientTripDetailProvider = FutureProvider.autoDispose
    .family<Trip?, String>(
      (ref, tripId) async {
        developer.log(
          'A obter detalhe da viagem $tripId.',
          name: 'ClientTripDetailProvider',
        );
        final getTripById = ref.watch(getTripByIdProvider);
        return getTripById(tripId);
      },
    );
