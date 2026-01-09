import 'dart:developer';

import '../entities/trip.dart';
import '../entities/trip_status.dart';

class TripStateMachine {
  const TripStateMachine();

  Trip transition({
    required Trip trip,
    required TripStatus nextStatus,
    required DateTime timestamp,
  }) {
    if (trip.status == TripStatus.extensionWindow &&
        nextStatus == TripStatus.finalized &&
        timestamp.difference(trip.updatedAt) < const Duration(minutes: 1)) {
      log(
        'TripStateMachine: extension window not elapsed for tripId=${trip.id}.',
        name: 'TripStateMachine',
      );
      throw StateError('Extension window has not elapsed.');
    }

    if (!canTransition(trip.status, nextStatus)) {
      log(
        'TripStateMachine: invalid transition from ${trip.status} to $nextStatus for tripId=${trip.id}.',
        name: 'TripStateMachine',
      );
      throw StateError('Invalid trip status transition.');
    }

    return trip.copyWith(status: nextStatus, updatedAt: timestamp);
  }

  bool canTransition(TripStatus from, TripStatus to) {
    if (from.isLocked) {
      return false;
    }

    final allowed = _allowedTransitions[from];
    return allowed != null && allowed.contains(to);
  }

  static const Map<TripStatus, Set<TripStatus>> _allowedTransitions = {
    TripStatus.requested: {
      TripStatus.assigned,
      TripStatus.cancelledByClient,
    },
    TripStatus.assigned: {
      TripStatus.accepted,
      TripStatus.declined,
      TripStatus.cancelledByClient,
      TripStatus.cancelledByDriver,
    },
    TripStatus.accepted: {
      TripStatus.enRoute,
      TripStatus.cancelledByClient,
      TripStatus.cancelledByDriver,
    },
    TripStatus.enRoute: {
      TripStatus.arrived,
      TripStatus.cancelledByClient,
      TripStatus.cancelledByDriver,
    },
    TripStatus.arrived: {
      TripStatus.inTrip,
      TripStatus.noShow,
      TripStatus.cancelledByClient,
      TripStatus.cancelledByDriver,
    },
    TripStatus.inTrip: {TripStatus.atDestination},
    TripStatus.atDestination: {TripStatus.extensionWindow},
    TripStatus.extensionWindow: {TripStatus.finalized},
    TripStatus.finalized: {TripStatus.charged},
  };
}
