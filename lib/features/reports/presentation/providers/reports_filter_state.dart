import 'package:flutter/material.dart';

import '../../../../core/domain/entities/sort_order.dart';
import '../../domain/entities/report_debt_filter.dart';
import '../../domain/entities/report_sort.dart';
import '../../domain/entities/report_type.dart';

class ReportsFilterState {
  const ReportsFilterState({
    required this.type,
    required this.dateRange,
    required this.debtFilter,
    required this.driverSearchText,
    required this.vehicleSearchText,
    required this.sortBy,
    required this.sortOrder,
  });

  final ReportType type;
  final DateTimeRange dateRange;
  final ReportDebtFilter debtFilter;
  final String driverSearchText;
  final String vehicleSearchText;
  final ReportSortBy sortBy;
  final SortOrder sortOrder;

  ReportsFilterState copyWith({
    ReportType? type,
    DateTimeRange? dateRange,
    ReportDebtFilter? debtFilter,
    String? driverSearchText,
    String? vehicleSearchText,
    ReportSortBy? sortBy,
    SortOrder? sortOrder,
  }) {
    return ReportsFilterState(
      type: type ?? this.type,
      dateRange: dateRange ?? this.dateRange,
      debtFilter: debtFilter ?? this.debtFilter,
      driverSearchText: driverSearchText ?? this.driverSearchText,
      vehicleSearchText: vehicleSearchText ?? this.vehicleSearchText,
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
