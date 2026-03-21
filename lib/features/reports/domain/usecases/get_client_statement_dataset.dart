import '../entities/client_statement_dataset.dart';
import '../entities/client_statement_query.dart';
import '../repositories/client_statement_repository.dart';

class GetClientStatementDataset {
  const GetClientStatementDataset(this._repository);

  final ClientStatementRepository _repository;

  Future<ClientStatementDataset> call(
    ClientStatementQuery query, {
    required int maxRecords,
  }) {
    return _repository.fetchDataset(query, maxRecords: maxRecords);
  }
}
