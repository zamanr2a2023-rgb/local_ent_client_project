import 'client_statement_entry.dart';
import 'client_statement_query.dart';

class ClientStatementPage {
  const ClientStatementPage({
    required this.entries,
    required this.nextCursor,
    required this.hasMore,
  });

  final List<ClientStatementEntry> entries;
  final ClientStatementCursor? nextCursor;
  final bool hasMore;
}
