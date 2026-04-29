import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/trip.dart';

class TripCompletionHandoffController extends StateNotifier<Map<String, Trip>> {
  TripCompletionHandoffController() : super(const {});

  void preserve(Trip trip, {required String source}) {
    developer.log(
      'CRITICAL: snapshot final preservado para handoff '
      '(trip=${trip.id}, state=${trip.state.name}, source=$source).',
      name: 'TripCompletionHandoffController',
      level: 1000,
    );
    state = {...state, trip.id: trip};
  }

  Trip? read(String tripId) {
    return state[tripId];
  }

  void clear(String tripId) {
    if (!state.containsKey(tripId)) {
      return;
    }
    final next = {...state}..remove(tripId);
    state = next;
  }
}

final tripCompletionHandoffProvider =
    StateNotifierProvider<TripCompletionHandoffController, Map<String, Trip>>(
      (ref) => TripCompletionHandoffController(),
    );
