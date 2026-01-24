import '../../../pricing/domain/entities/tariff.dart';

enum AdminTariffStatus { idle, loading, saving, success, error }

class AdminTariffState {
  final AdminTariffStatus status;
  final Tariff? tariff;
  final String? errorMessage;

  const AdminTariffState({
    required this.status,
    this.tariff,
    this.errorMessage,
  });

  const AdminTariffState.idle()
      : status = AdminTariffStatus.idle,
        tariff = null,
        errorMessage = null;

  bool get isLoading => status == AdminTariffStatus.loading;

  bool get isSaving => status == AdminTariffStatus.saving;

  AdminTariffState copyWith({
    AdminTariffStatus? status,
    Tariff? tariff,
    String? errorMessage,
  }) {
    return AdminTariffState(
      status: status ?? this.status,
      tariff: tariff ?? this.tariff,
      errorMessage: errorMessage,
    );
  }
}
