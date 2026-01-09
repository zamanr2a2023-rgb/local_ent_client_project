import 'report_period.dart';
import 'trips_report_grouping.dart';

class TripsReportRequest {
  const TripsReportRequest({
    required this.period,
    required this.grouping,
  });

  final ReportPeriod period;
  final TripsReportGrouping grouping;
}
