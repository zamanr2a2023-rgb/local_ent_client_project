import '../../domain/entities/payment_details.dart';

enum PaymentSummaryStatus {
  initial,
  loading,
  ready,
  updating,
  failure,
}

enum PaymentSummaryFailureReason {
  loadFailed,
  updateFailed,
}

class PaymentSummaryState {
  const PaymentSummaryState({
    required this.status,
    this.details,
    this.failureReason,
  });

  final PaymentSummaryStatus status;
  final PaymentDetails? details;
  final PaymentSummaryFailureReason? failureReason;

  const PaymentSummaryState.initial()
      : status = PaymentSummaryStatus.initial,
        details = null,
        failureReason = null;

  PaymentSummaryState copyWith({
    PaymentSummaryStatus? status,
    PaymentDetails? details,
    PaymentSummaryFailureReason? failureReason,
    bool clearFailure = false,
  }) {
    return PaymentSummaryState(
      status: status ?? this.status,
      details: details ?? this.details,
      failureReason: clearFailure ? null : failureReason ?? this.failureReason,
    );
  }
}
