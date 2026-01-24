import 'report_date_range.dart';
import 'report_type.dart';

class ReportQuery {
  const ReportQuery({required this.type, required this.dateRange});

  final ReportType type;
  final ReportDateRange dateRange;
}
