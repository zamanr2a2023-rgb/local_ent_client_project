import 'report_date_range.dart';
import 'report_debt_filter.dart';
import 'report_sort.dart';
import 'report_type.dart';

class ReportQuery {
  const ReportQuery({
    required this.type,
    required this.dateRange,
    this.debtFilter = ReportDebtFilter.all,
    this.searchText,
    this.clientSearchText,
    this.driverSearchText,
    this.vehicleSearchText,
    this.sort = const ReportSort(),
  });

  final ReportType type;
  final ReportDateRange dateRange;
  final ReportDebtFilter debtFilter;
  final String? searchText;
  final String? clientSearchText;
  final String? driverSearchText;
  final String? vehicleSearchText;
  final ReportSort sort;
}
