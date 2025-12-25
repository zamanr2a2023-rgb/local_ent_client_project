import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../domain/entities/fare_estimate.dart';
import '../../domain/entities/trip.dart';
import 'trip_failure_reason.dart';

enum TripStateStatus {
  initial,
  loading,
  success,
  failure,
}

class TripState {
  const TripState({
    required this.status,
    this.fareEstimate,
    this.activeTrip,
    this.completedTrip,
    this.failureReason,
    this.polyline,
  });

  final TripStateStatus status;
  final FareEstimate? fareEstimate;
  final Trip? activeTrip;
  final Trip? completedTrip;
  final TripFailureReason? failureReason;
  final List<LatLng>? polyline;

  factory TripState.initial() {
    return const TripState(status: TripStateStatus.initial);
  }

  TripState copyWith({
    TripStateStatus? status,
    FareEstimate? fareEstimate,
    Trip? activeTrip,
    Trip? completedTrip,
    TripFailureReason? failureReason,
    List<LatLng>? polyline,
    bool clearCompletedTrip = false,
  }) {
    return TripState(
      status: status ?? this.status,
      fareEstimate: fareEstimate ?? this.fareEstimate,
      activeTrip: activeTrip ?? this.activeTrip,
      completedTrip:
          clearCompletedTrip ? null : completedTrip ?? this.completedTrip,
      failureReason: failureReason,
      polyline: polyline ?? this.polyline,
    );
  }
}
