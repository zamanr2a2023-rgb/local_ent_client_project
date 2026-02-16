import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/trip.dart';
import '../../domain/entities/trip_status_timer.dart';
import '../../application/providers/trips_domain_providers.dart';

final tripStatusTimerStreamProvider = StreamProvider.autoDispose
    .family<TripStatusTimer, Trip>((ref, trip) {
      final getTripStatusTimer = ref.watch(getTripStatusTimerProvider);

      if (trip.statusEnteredAt == null) {
        developer.log(
          'statusEnteredAt em falta para temporizador de estado.',
          name: 'TripStatusTimerProvider',
          error: {'tripId': trip.id, 'state': trip.state.name},
        );
        return Stream<TripStatusTimer>.error(
          StateError('missing_status_entered_at'),
        );
      }

      Stream<TripStatusTimer> stream() async* {
        while (true) {
          final timer = getTripStatusTimer(
            state: trip.state,
            statusEnteredAt: trip.statusEnteredAt,
            now: DateTime.now(),
          );
          if (timer != null) {
            yield timer;
          }
          await Future<void>.delayed(const Duration(seconds: 1));
        }
      }

      return stream();
    });
