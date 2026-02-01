enum AdminVehicleActionStatus { idle, loading, success, error }

enum AdminVehicleActionError { missingFields, requestFailed }

enum AdminVehicleActionType { create, update, delete }

class AdminVehicleActionState {
  final AdminVehicleActionStatus status;
  final AdminVehicleActionError? error;
  final AdminVehicleActionType? action;

  const AdminVehicleActionState({
    required this.status,
    required this.error,
    required this.action,
  });

  const AdminVehicleActionState.idle()
      : status = AdminVehicleActionStatus.idle,
        error = null,
        action = null;

  bool get isLoading => status == AdminVehicleActionStatus.loading;

  AdminVehicleActionState copyWith({
    AdminVehicleActionStatus? status,
    AdminVehicleActionError? error,
    AdminVehicleActionType? action,
  }) {
    return AdminVehicleActionState(
      status: status ?? this.status,
      error: error,
      action: action ?? this.action,
    );
  }
}
