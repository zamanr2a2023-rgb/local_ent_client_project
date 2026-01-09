import 'trips_report_grouping.dart';
import 'trips_report_metrics.dart';

class TripsReportRow {
  const TripsReportRow({
    required this.id,
    required this.grouping,
    required this.metrics,
    required this.isUnassigned,
    this.label,
    this.secondaryLabel,
  });

  final String id;
  final TripsReportGrouping grouping;
  final TripsReportMetrics metrics;
  final bool isUnassigned;
  final String? label;
  final String? secondaryLabel;
}
