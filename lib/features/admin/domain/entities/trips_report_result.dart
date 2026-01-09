import 'report_period.dart';
import 'trips_report_grouping.dart';
import 'trips_report_metrics.dart';
import 'trips_report_row.dart';

class TripsReportResult {
  const TripsReportResult({
    required this.period,
    required this.grouping,
    required this.summary,
    required this.rows,
  });

  final ReportPeriod period;
  final TripsReportGrouping grouping;
  final TripsReportMetrics summary;
  final List<TripsReportRow> rows;

  TripsReportResult copyWith({
    ReportPeriod? period,
    TripsReportGrouping? grouping,
    TripsReportMetrics? summary,
    List<TripsReportRow>? rows,
  }) {
    return TripsReportResult(
      period: period ?? this.period,
      grouping: grouping ?? this.grouping,
      summary: summary ?? this.summary,
      rows: rows ?? this.rows,
    );
  }

  static TripsReportResult empty({
    required ReportPeriod period,
    required TripsReportGrouping grouping,
  }) {
    return TripsReportResult(
      period: period,
      grouping: grouping,
      summary: TripsReportMetrics.zero,
      rows: const [],
    );
  }
}
