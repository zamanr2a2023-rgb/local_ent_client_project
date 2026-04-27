import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/trips_domain_providers.dart';
import '../../domain/entities/trip.dart';

final tripCompletionTripProvider = StreamProvider.autoDispose
    .family<Trip?, String>((ref, tripId) {
      final normalizedTripId = tripId.trim();
      if (normalizedTripId.isEmpty) {
        developer.log(
          'CRITICAL: tripId vazio no ecrã de conclusão.',
          name: 'TripCompletionTripProvider',
          level: 1000,
        );
        return Stream<Trip?>.value(null);
      }
      developer.log(
        'A observar viagem finalizada $normalizedTripId.',
        name: 'TripCompletionTripProvider',
        level: 1000,
      );
      return ref.watch(watchTripByIdProvider)(normalizedTripId);
    });
