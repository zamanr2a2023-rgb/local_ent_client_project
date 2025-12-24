import 'driver_status_failure_reason.dart';

enum DriverStatusType { initial, loading, ready, failure }

class DriverStatusState {
  const DriverStatusState({
    required this.status,
    required this.isOnline,
    this.isSaving = false,
    this.failureReason,
  });

  const DriverStatusState.initial()
    : status = DriverStatusType.initial,
      isOnline = false,
      isSaving = false,
      failureReason = null;

  final DriverStatusType status;
  final bool isOnline;
  final bool isSaving;
  final DriverStatusFailureReason? failureReason;

  DriverStatusState copyWith({
    DriverStatusType? status,
    bool? isOnline,
    bool? isSaving,
    DriverStatusFailureReason? failureReason,
  }) {
    return DriverStatusState(
      status: status ?? this.status,
      isOnline: isOnline ?? this.isOnline,
      isSaving: isSaving ?? this.isSaving,
      failureReason: failureReason,
    );
  }
}
