import '../../domain/entities/report_date_range.dart';
import '../../domain/entities/report_query.dart';
import '../../domain/entities/report_sort.dart';
import '../../domain/entities/report_type.dart';
import 'reports_filter_state.dart';

ReportQuery buildReportQueryFromFilter(ReportsFilterState filter) {
  return ReportQuery(
    type: filter.type,
    dateRange: ReportDateRange(
      start: filter.dateRange.start,
      end: filter.dateRange.end,
    ),
    debtFilter: filter.debtFilter,
    searchText: filter.searchText,
    clientSearchText: shouldShowClientFilter(filter.type)
        ? filter.clientSearchText
        : null,
    driverSearchText: shouldShowDriverFilter(filter.type)
        ? filter.driverSearchText
        : null,
    vehicleSearchText: shouldShowVehicleFilter(filter.type)
        ? filter.vehicleSearchText
        : null,
    sort: ReportSort(by: filter.sortBy, order: filter.sortOrder),
  );
}

bool shouldShowClientFilter(ReportType type) {
  switch (type) {
    case ReportType.client:
      return false;
    case ReportType.driver:
    case ReportType.vehicle:
    case ReportType.period:
      return true;
  }
}

bool shouldShowDriverFilter(ReportType type) {
  switch (type) {
    case ReportType.driver:
      return false;
    case ReportType.client:
    case ReportType.vehicle:
    case ReportType.period:
      return true;
  }
}

bool shouldShowVehicleFilter(ReportType type) {
  switch (type) {
    case ReportType.vehicle:
      return false;
    case ReportType.client:
    case ReportType.driver:
    case ReportType.period:
      return true;
  }
}
