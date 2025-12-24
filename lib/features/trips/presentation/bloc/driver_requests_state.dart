import '../../domain/entities/trip.dart';
import 'driver_requests_failure_reason.dart';

enum DriverRequestsStatus { initial, loading, ready, failure }

class DriverRequestsState {
  const DriverRequestsState({
    required this.status,
    required this.requests,
    this.selectedTripId,
    this.isUpdating = false,
    this.failureReason,
  });

  const DriverRequestsState.initial()
    : status = DriverRequestsStatus.initial,
      requests = const [],
      selectedTripId = null,
      isUpdating = false,
      failureReason = null;

  final DriverRequestsStatus status;
  final List<Trip> requests;
  final String? selectedTripId;
  final bool isUpdating;
  final DriverRequestsFailureReason? failureReason;

  DriverRequestsState copyWith({
    DriverRequestsStatus? status,
    List<Trip>? requests,
    String? selectedTripId,
    bool? isUpdating,
    DriverRequestsFailureReason? failureReason,
  }) {
    return DriverRequestsState(
      status: status ?? this.status,
      requests: requests ?? this.requests,
      selectedTripId: selectedTripId ?? this.selectedTripId,
      isUpdating: isUpdating ?? this.isUpdating,
      failureReason: failureReason,
    );
  }
}
