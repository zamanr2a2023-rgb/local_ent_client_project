enum AdminTransportTypeActionStatus { idle, loading, success, error }

enum AdminTransportTypeActionError { missingFields, requestFailed }

class AdminTransportTypeActionState {
  final AdminTransportTypeActionStatus status;
  final AdminTransportTypeActionError? error;

  const AdminTransportTypeActionState({
    required this.status,
    required this.error,
  });

  const AdminTransportTypeActionState.idle()
      : status = AdminTransportTypeActionStatus.idle,
        error = null;

  AdminTransportTypeActionState copyWith({
    AdminTransportTypeActionStatus? status,
    AdminTransportTypeActionError? error,
  }) {
    return AdminTransportTypeActionState(
      status: status ?? this.status,
      error: error,
    );
  }

  bool get isLoading => status == AdminTransportTypeActionStatus.loading;
}
