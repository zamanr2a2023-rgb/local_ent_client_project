import '../entities/client_statement_reconciliation.dart';
import '../repositories/client_statement_repository.dart';

class GetClientStatementReconciliation {
  GetClientStatementReconciliation(this._repository);

  final ClientStatementRepository _repository;

  Future<ClientStatementReconciliation> call({
    required String? clientId,
    required DateTime periodStart,
    required DateTime periodEnd,
  }) {
    return _repository.fetchReconciliation(
      clientId: clientId,
      periodStart: periodStart,
      periodEnd: periodEnd,
    );
  }
}
