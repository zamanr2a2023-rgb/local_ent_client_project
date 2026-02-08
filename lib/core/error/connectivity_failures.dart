import 'failure.dart';

class ConnectivityFailures {
  ConnectivityFailures._();

  static const String criticalOperationOfflineCode =
      'critical_operation_offline';

  static Failure criticalOperationRequiresInternet({
    required String operationDescription,
  }) {
    return Failure(
      'Sem internet para executar "$operationDescription". Tente novamente quando a ligação voltar.',
      code: criticalOperationOfflineCode,
    );
  }
}
