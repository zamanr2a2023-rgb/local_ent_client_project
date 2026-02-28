import 'package:flutter/material.dart';

import '../../domain/entities/report_debt_filter.dart';
import '../../domain/entities/report_type.dart';

class ReportsFilterState {
  const ReportsFilterState({
    required this.type,
    required this.dateRange,
    required this.debtFilter,
    required this.driverSearchText,
    required this.vehicleSearchText,
  });

  final ReportType type;
  final DateTimeRange dateRange;
  final ReportDebtFilter debtFilter;
  final String driverSearchText;
  final String vehicleSearchText;

  ReportsFilterState copyWith({
    ReportType? type,
    DateTimeRange? dateRange,
    ReportDebtFilter? debtFilter,
    String? driverSearchText,
    String? vehicleSearchText,
  }) {
    return ReportsFilterState(
      type: type ?? this.type,
      dateRange: dateRange ?? this.dateRange,
      debtFilter: debtFilter ?? this.debtFilter,
      driverSearchText: driverSearchText ?? this.driverSearchText,
      vehicleSearchText: vehicleSearchText ?? this.vehicleSearchText,
    );
  }
}
