import 'report_date_range.dart';

class DriverStatementQuery {
  DriverStatementQuery({
    String? driverId,
    String? driverName,
    required this.dateRange,
  }) : driverId = _normalize(driverId),
       driverName = _normalize(driverName);

  final String? driverId;
  final String? driverName;
  final ReportDateRange dateRange;

  static String? _normalize(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }
}
