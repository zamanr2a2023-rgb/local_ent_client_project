import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/trip.dart';

class CurrentTripController extends StateNotifier<Trip?> {
  CurrentTripController() : super(null);

  void setTrip(Trip trip) {
    if (!mounted) {
      return;
    }
    state = trip;
  }

  void clear() {
    if (!mounted) {
      return;
    }
    state = null;
  }
}

final currentTripProvider = StateNotifierProvider<CurrentTripController, Trip?>(
  (ref) {
    return CurrentTripController();
  },
);
