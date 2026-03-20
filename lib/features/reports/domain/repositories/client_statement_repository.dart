import '../entities/client_statement_dataset.dart';
import '../entities/client_statement_page.dart';
import '../entities/client_statement_query.dart';
import '../entities/client_statement_reconciliation.dart';

abstract class ClientStatementRepository {
  Future<ClientStatementPage> fetchPage(ClientStatementQuery query);

  Future<ClientStatementDataset> fetchDataset(
    ClientStatementQuery query, {
    required int maxRecords,
  });

  Future<ClientStatementReconciliation> fetchReconciliation({
    required String? clientId,
    required DateTime periodStart,
    required DateTime periodEnd,
  });
}
