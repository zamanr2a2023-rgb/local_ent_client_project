import 'report_date_range.dart';

class DriverStatementQuery {
  const DriverStatementQuery({
    required this.driverId,
    required this.driverName,
    required this.dateRange,
  });

  final String driverId;
  final String driverName;
  final ReportDateRange dateRange;
}
