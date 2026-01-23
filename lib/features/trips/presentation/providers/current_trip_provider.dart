import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/trip.dart';

class CurrentTripController extends StateNotifier<Trip?> {
  CurrentTripController() : super(null);

  void setTrip(Trip trip) {
    state = trip;
  }

  void clear() {
    state = null;
  }
}

final currentTripProvider = StateNotifierProvider<CurrentTripController, Trip?>(
  (ref) {
    return CurrentTripController();
  },
);
