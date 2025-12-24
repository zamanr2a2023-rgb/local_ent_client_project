import '../../domain/entities/trip.dart';
import 'driver_trip_failure_reason.dart';

enum DriverTripStatus { initial, loading, ready, failure }

class DriverTripState {
  const DriverTripState({required this.status, this.trip, this.failureReason});

  const DriverTripState.initial()
    : status = DriverTripStatus.initial,
      trip = null,
      failureReason = null;

  final DriverTripStatus status;
  final Trip? trip;
  final DriverTripFailureReason? failureReason;

  DriverTripState copyWith({
    DriverTripStatus? status,
    Trip? trip,
    DriverTripFailureReason? failureReason,
  }) {
    return DriverTripState(
      status: status ?? this.status,
      trip: trip ?? this.trip,
      failureReason: failureReason,
    );
  }
}
