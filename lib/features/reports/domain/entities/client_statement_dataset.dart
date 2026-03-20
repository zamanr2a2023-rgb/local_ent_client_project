import 'client_statement_entry.dart';

class ClientStatementDataset {
  const ClientStatementDataset({
    required this.entries,
    required this.isComplete,
  });

  final List<ClientStatementEntry> entries;
  final bool isComplete;
}
