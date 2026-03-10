import '../../domain/entities/admin_transport_type_update_result.dart';

enum AdminTransportTypeActionStatus { idle, loading, success, error }

enum AdminTransportTypeActionError { missingFields, requestFailed }

enum AdminTransportTypeActionType { create, update }

class AdminTransportTypeActionState {
  final AdminTransportTypeActionStatus status;
  final AdminTransportTypeActionError? error;
  final AdminTransportTypeActionType? action;
  final AdminTransportTypeUpdateResult? result;

  const AdminTransportTypeActionState({
    required this.status,
    required this.error,
    required this.action,
    required this.result,
  });

  const AdminTransportTypeActionState.idle()
    : status = AdminTransportTypeActionStatus.idle,
      error = null,
      action = null,
      result = null;

  AdminTransportTypeActionState copyWith({
    AdminTransportTypeActionStatus? status,
    AdminTransportTypeActionError? error,
    AdminTransportTypeActionType? action,
    AdminTransportTypeUpdateResult? result,
    bool clearResult = false,
  }) {
    return AdminTransportTypeActionState(
      status: status ?? this.status,
      error: error,
      action: action ?? this.action,
      result: clearResult ? null : result ?? this.result,
    );
  }

  bool get isLoading => status == AdminTransportTypeActionStatus.loading;
}
