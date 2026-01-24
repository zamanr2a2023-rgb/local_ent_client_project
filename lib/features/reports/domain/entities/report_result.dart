import 'report_query.dart';
import 'report_row.dart';

class ReportResult {
  const ReportResult({
    required this.query,
    required this.rows,
    required this.generatedAt,
  });

  final ReportQuery query;
  final List<ReportRow> rows;
  final DateTime generatedAt;
}
