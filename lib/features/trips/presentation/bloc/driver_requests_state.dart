import '../../domain/entities/trip.dart';

enum DriverRequestsStatus { initial, loading, ready, failure }

class DriverRequestsState {
  const DriverRequestsState({
    required this.status,
    required this.requests,
    this.selectedTripId,
    this.isUpdating = false,
    this.message,
  });

  const DriverRequestsState.initial()
    : status = DriverRequestsStatus.initial,
      requests = const [],
      selectedTripId = null,
      isUpdating = false,
      message = null;

  final DriverRequestsStatus status;
  final List<Trip> requests;
  final String? selectedTripId;
  final bool isUpdating;
  final String? message;

  DriverRequestsState copyWith({
    DriverRequestsStatus? status,
    List<Trip>? requests,
    String? selectedTripId,
    bool? isUpdating,
    String? message,
  }) {
    return DriverRequestsState(
      status: status ?? this.status,
      requests: requests ?? this.requests,
      selectedTripId: selectedTripId ?? this.selectedTripId,
      isUpdating: isUpdating ?? this.isUpdating,
      message: message,
    );
  }
}
