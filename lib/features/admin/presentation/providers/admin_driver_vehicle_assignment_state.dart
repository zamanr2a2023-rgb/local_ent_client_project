enum AdminDriverVehicleAssignmentStatus { idle, loading, success, error }

enum AdminDriverVehicleAssignmentError { requestFailed }

class AdminDriverVehicleAssignmentState {
  final AdminDriverVehicleAssignmentStatus status;
  final AdminDriverVehicleAssignmentError? error;

  const AdminDriverVehicleAssignmentState({
    required this.status,
    required this.error,
  });

  const AdminDriverVehicleAssignmentState.idle()
      : status = AdminDriverVehicleAssignmentStatus.idle,
        error = null;

  AdminDriverVehicleAssignmentState copyWith({
    AdminDriverVehicleAssignmentStatus? status,
    AdminDriverVehicleAssignmentError? error,
  }) {
    return AdminDriverVehicleAssignmentState(
      status: status ?? this.status,
      error: error,
    );
  }

  bool get isLoading => status == AdminDriverVehicleAssignmentStatus.loading;
}
