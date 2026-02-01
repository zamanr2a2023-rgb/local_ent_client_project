enum AdminUserActionStatus { idle, loading, success, error }

enum AdminUserActionError {
  missingFields,
  emailInUse,
  weakPassword,
  invalidEmail,
  operationNotAllowed,
  requestFailed,
}

enum AdminUserActionType { create, update, delete }

class AdminUserActionState {
  final AdminUserActionStatus status;
  final AdminUserActionError? error;
  final AdminUserActionType? action;

  const AdminUserActionState({
    required this.status,
    this.error,
    this.action,
  });

  const AdminUserActionState.idle()
      : status = AdminUserActionStatus.idle,
        error = null,
        action = null;

  AdminUserActionState copyWith({
    AdminUserActionStatus? status,
    AdminUserActionError? error,
    AdminUserActionType? action,
  }) {
    return AdminUserActionState(
      status: status ?? this.status,
      error: error,
      action: action ?? this.action,
    );
  }

  bool get isLoading => status == AdminUserActionStatus.loading;
}
