import '../../domain/entities/trip.dart';

enum DriverTripStatus { initial, loading, ready, failure }

class DriverTripState {
  const DriverTripState({required this.status, this.trip, this.message});

  const DriverTripState.initial()
    : status = DriverTripStatus.initial,
      trip = null,
      message = null;

  final DriverTripStatus status;
  final Trip? trip;
  final String? message;

  DriverTripState copyWith({
    DriverTripStatus? status,
    Trip? trip,
    String? message,
  }) {
    return DriverTripState(
      status: status ?? this.status,
      trip: trip,
      message: message,
    );
  }
}
