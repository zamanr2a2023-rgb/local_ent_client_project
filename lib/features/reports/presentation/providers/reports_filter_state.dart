import 'package:flutter/material.dart';

import '../../domain/entities/report_type.dart';

class ReportsFilterState {
  const ReportsFilterState({
    required this.type,
    required this.dateRange,
  });

  final ReportType type;
  final DateTimeRange dateRange;

  ReportsFilterState copyWith({
    ReportType? type,
    DateTimeRange? dateRange,
  }) {
    return ReportsFilterState(
      type: type ?? this.type,
      dateRange: dateRange ?? this.dateRange,
    );
  }
}
