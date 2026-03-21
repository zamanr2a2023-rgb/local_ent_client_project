import 'operational_report_summary.dart';

class OperationalReportGroupRow {
  const OperationalReportGroupRow({
    required this.groupKey,
    required this.label,
    required this.summary,
    this.entityId,
    this.periodStart,
  });

  final String groupKey;
  final String label;
  final OperationalReportSummary summary;
  final String? entityId;
  final DateTime? periodStart;
}
