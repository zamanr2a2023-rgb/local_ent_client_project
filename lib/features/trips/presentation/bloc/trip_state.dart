import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../domain/entities/fare_estimate.dart';
import '../../domain/entities/trip.dart';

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
    this.errorMessage,
    this.polyline,
  });

  final TripStateStatus status;
  final FareEstimate? fareEstimate;
  final Trip? activeTrip;
  final String? errorMessage;
  final List<LatLng>? polyline;

  factory TripState.initial() {
    return const TripState(status: TripStateStatus.initial);
  }

  TripState copyWith({
    TripStateStatus? status,
    FareEstimate? fareEstimate,
    Trip? activeTrip,
    String? errorMessage,
    List<LatLng>? polyline,
  }) {
    return TripState(
      status: status ?? this.status,
      fareEstimate: fareEstimate ?? this.fareEstimate,
      activeTrip: activeTrip ?? this.activeTrip,
      errorMessage: errorMessage,
      polyline: polyline ?? this.polyline,
    );
  }
}
