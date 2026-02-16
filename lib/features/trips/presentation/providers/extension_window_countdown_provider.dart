import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/trip_state.dart';
import '../../application/providers/trips_domain_providers.dart';
import 'current_trip_provider.dart';

final extensionWindowCountdownProvider = StreamProvider.autoDispose<Duration>((
  ref,
) {
  final trip = ref.watch(currentTripProvider);
  final getRemaining = ref.watch(getExtensionWindowRemainingProvider);

  if (trip == null || trip.state != TripState.extensionWindow) {
    return Stream.value(Duration.zero);
  }

  final startedAt = trip.timestamps.extensionWindowAt;

  Stream<Duration> countdown() async* {
    yield getRemaining(startedAt: startedAt, now: DateTime.now());
    await for (final _ in Stream<void>.periodic(const Duration(seconds: 1))) {
      yield getRemaining(startedAt: startedAt, now: DateTime.now());
    }
  }

  return countdown();
});
