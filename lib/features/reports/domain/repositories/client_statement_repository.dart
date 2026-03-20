import '../entities/client_statement_page.dart';
import '../entities/client_statement_query.dart';
import '../entities/client_statement_reconciliation.dart';

abstract class ClientStatementRepository {
  Future<ClientStatementPage> fetchPage(ClientStatementQuery query);

  Future<ClientStatementReconciliation> fetchReconciliation({
    required String clientId,
    required DateTime periodStart,
    required DateTime periodEnd,
  });
}
