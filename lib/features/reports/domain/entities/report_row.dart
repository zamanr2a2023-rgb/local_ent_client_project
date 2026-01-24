import 'report_metrics.dart';

class ReportRow {
  const ReportRow({
    required this.label,
    required this.metrics,
    this.periodStart,
  });

  final String label;
  final ReportMetrics metrics;
  final DateTime? periodStart;
}
