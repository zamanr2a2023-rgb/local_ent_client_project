import 'dart:developer' as developer;

import '../entities/trip.dart';
import '../entities/trip_event.dart';
import '../entities/trip_event_type.dart';
import '../entities/trip_cancellation_actor.dart';
import '../entities/trip_cancellation_info.dart';
import '../entities/trip_cancellation_type.dart';
import '../entities/trip_state.dart';
import '../entities/trip_timeline_entry.dart';

class BuildTripTimeline {
  List<TripTimelineEntry> call({
    required Trip trip,
    required List<TripEvent> events,
  }) {
    developer.log(
      'A construir timeline para a viagem ${trip.id}.',
      name: 'BuildTripTimeline',
    );
    final entries = events
        .where(
          (event) =>
              event.createdAt != null &&
              event.type == TripEventType.stateTransition,
        )
        .map(
          (event) => TripTimelineEntry(
            state: event.toState,
            timestamp: event.createdAt!,
          ),
        )
        .toList();
    if (entries.isNotEmpty) {
      entries.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      return entries;
    }
    final fallback = _fromTimestamps(trip);
    fallback.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return fallback;
  }

  List<TripTimelineEntry> _fromTimestamps(Trip trip) {
    final timestamps = trip.timestamps;
    final entries = <TripTimelineEntry>[];
    void addEntry(TripState state, DateTime? timestamp) {
      if (timestamp == null) {
        return;
      }
      entries.add(TripTimelineEntry(state: state, timestamp: timestamp));
    }

    addEntry(TripState.requested, timestamps.requestedAt);
    addEntry(TripState.driverAccepted, timestamps.acceptedAt);
    addEntry(TripState.driverArrived, timestamps.arrivedAt);
    addEntry(TripState.inTrip, timestamps.startedAt);
    addEntry(TripState.arrivedDestination, timestamps.arrivedDestinationAt);
    addEntry(TripState.extensionWindow, timestamps.extensionWindowAt);
    addEntry(TripState.completed, timestamps.completedAt);
    if (timestamps.cancelledAt != null) {
      addEntry(
        _cancellationState(trip.cancellationInfo),
        timestamps.cancelledAt,
      );
    }

    if (entries.isEmpty && timestamps.createdAt != null) {
      entries.add(
        TripTimelineEntry(
          state: TripState.requested,
          timestamp: timestamps.createdAt!,
        ),
      );
    }

    return entries;
  }

  TripState _cancellationState(TripCancellationInfo? info) {
    if (info?.type == TripCancellationType.noShow) {
      return TripState.noShow;
    }
    if (info?.actor == TripCancellationActor.driver ||
        info?.type == TripCancellationType.driver) {
      return TripState.cancelledByDriver;
    }
    return TripState.cancelledByClient;
  }
}
