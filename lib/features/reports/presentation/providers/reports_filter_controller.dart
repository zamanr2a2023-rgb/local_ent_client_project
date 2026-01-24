import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/report_type.dart';
import 'reports_filter_state.dart';

class ReportsFilterController extends StateNotifier<ReportsFilterState> {
  ReportsFilterController()
      : super(
          ReportsFilterState(
            type: ReportType.client,
            dateRange: DateTimeRange(
              start: DateTime.now().subtract(const Duration(days: 30)),
              end: DateTime.now(),
            ),
          ),
        );

  void updateType(ReportType type) {
    developer.log(
      'A atualizar tipo de relatório para $type.',
      name: 'ReportsFilterController',
    );
    state = state.copyWith(type: type);
  }

  void updateDateRange(DateTimeRange range) {
    developer.log(
      'A atualizar intervalo ${range.start} - ${range.end}.',
      name: 'ReportsFilterController',
    );
    state = state.copyWith(dateRange: range);
  }
}

final reportsFilterProvider =
    StateNotifierProvider<ReportsFilterController, ReportsFilterState>((ref) {
  return ReportsFilterController();
});
