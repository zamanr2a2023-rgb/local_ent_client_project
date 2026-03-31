enum TripPackageCancellationReasonCode {
  clientCancelled('client_cancelled'),
  operationalPreExecutionFailed('operational_pre_execution_failed'),
  adminCancelled('admin_cancelled'),
  packageDeleted('package_deleted')
  ;

  const TripPackageCancellationReasonCode(this.code);

  final String code;

  static TripPackageCancellationReasonCode fromCode(String raw) {
    return TripPackageCancellationReasonCode.values.firstWhere(
      (value) => value.code == raw,
      orElse: () => throw ArgumentError.value(
        raw,
        'raw',
        'Motivo de cancelamento de package inválido.',
      ),
    );
  }
}

class TripPackageCancellation {
  const TripPackageCancellation({
    required this.reasonCode,
    this.reasonLabel,
    this.cancelledAt,
    this.cancelledBy,
  });

  final TripPackageCancellationReasonCode reasonCode;
  final String? reasonLabel;
  final DateTime? cancelledAt;
  final String? cancelledBy;
}
