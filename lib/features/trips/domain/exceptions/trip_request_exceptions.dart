import '../../../../core/domain/value_objects/money.dart';

class TripLimitExceededDetails {
  TripLimitExceededDetails({
    required this.operation,
    required this.balanceBefore,
    required this.debitAmount,
    required this.balanceAfter,
    required this.creditLimit,
  }) : assert(
         balanceBefore.currency == debitAmount.currency &&
             debitAmount.currency == balanceAfter.currency &&
             balanceAfter.currency == creditLimit.currency,
         'Todos os montantes devem ter a mesma moeda.',
       );

  final String operation;
  final Money balanceBefore;
  final Money debitAmount;
  final Money balanceAfter;
  final Money creditLimit;
}

class TripRequestLimitExceededException implements Exception {
  const TripRequestLimitExceededException(this.details);

  final TripLimitExceededDetails details;

  @override
  String toString() {
    return 'TripRequestLimitExceededException(operation: ${details.operation})';
  }
}

class TripRequestSubmissionException implements Exception {
  const TripRequestSubmissionException({
    required this.message,
    this.code,
  });

  final String message;
  final String? code;

  @override
  String toString() {
    return 'TripRequestSubmissionException(code: $code, message: $message)';
  }
}
