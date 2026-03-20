import 'driver_statement_entry.dart';
import 'driver_statement_query.dart';
import 'driver_statement_summary.dart';

class DriverStatementPage {
  const DriverStatementPage({
    required this.query,
    required this.entries,
    required this.summary,
    required this.isComplete,
    required this.generatedAt,
  });

  final DriverStatementQuery query;
  final List<DriverStatementEntry> entries;
  final DriverStatementSummary summary;
  final bool isComplete;
  final DateTime generatedAt;
}
