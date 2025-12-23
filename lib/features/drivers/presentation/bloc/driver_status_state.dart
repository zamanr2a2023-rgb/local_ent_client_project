enum DriverStatusType { initial, loading, ready, failure }

class DriverStatusState {
  const DriverStatusState({
    required this.status,
    required this.isOnline,
    this.isSaving = false,
    this.message,
  });

  const DriverStatusState.initial()
    : status = DriverStatusType.initial,
      isOnline = false,
      isSaving = false,
      message = null;

  final DriverStatusType status;
  final bool isOnline;
  final bool isSaving;
  final String? message;

  DriverStatusState copyWith({
    DriverStatusType? status,
    bool? isOnline,
    bool? isSaving,
    String? message,
  }) {
    return DriverStatusState(
      status: status ?? this.status,
      isOnline: isOnline ?? this.isOnline,
      isSaving: isSaving ?? this.isSaving,
      message: message,
    );
  }
}
