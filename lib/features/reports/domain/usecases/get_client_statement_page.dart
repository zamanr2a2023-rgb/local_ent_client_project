import '../entities/client_statement_page.dart';
import '../entities/client_statement_query.dart';
import '../repositories/client_statement_repository.dart';

class GetClientStatementPage {
  GetClientStatementPage(this._repository);

  final ClientStatementRepository _repository;

  Future<ClientStatementPage> call(ClientStatementQuery query) {
    return _repository.fetchPage(query);
  }
}
