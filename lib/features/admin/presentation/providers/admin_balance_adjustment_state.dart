enum AdminBalanceAdjustmentStatus { idle, loading, success, error }

enum AdminBalanceAdjustmentError {
  missingFields,
  invalidAmount,
  missingFx,
  missingAdmin,
  requestFailed,
}

class AdminBalanceAdjustmentState {
  const AdminBalanceAdjustmentState({
    required this.status,
    this.error,
  });

  const AdminBalanceAdjustmentState.idle()
    : status = AdminBalanceAdjustmentStatus.idle,
      error = null;

  final AdminBalanceAdjustmentStatus status;
  final AdminBalanceAdjustmentError? error;

  bool get isLoading => status == AdminBalanceAdjustmentStatus.loading;

  AdminBalanceAdjustmentState copyWith({
    AdminBalanceAdjustmentStatus? status,
    AdminBalanceAdjustmentError? error,
  }) {
    return AdminBalanceAdjustmentState(
      status: status ?? this.status,
      error: error,
    );
  }
}
