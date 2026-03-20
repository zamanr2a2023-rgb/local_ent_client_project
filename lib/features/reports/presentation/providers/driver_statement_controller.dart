import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/reports_domain_providers.dart';
import '../../domain/entities/driver_statement_entry.dart';
import '../../domain/entities/driver_statement_page.dart';
import '../../domain/entities/driver_statement_query.dart';
import '../../domain/entities/driver_statement_summary.dart';
import '../../domain/entities/report_date_range.dart';
import '../../domain/usecases/get_driver_statement_page.dart';

enum DriverStatementFailure {
  loadFailed,
}

class DriverStatementState {
  const DriverStatementState({
    required this.isInitialized,
    required this.isLoading,
    required this.dateRange,
    required this.selectedDriverId,
    required this.selectedDriverName,
    required this.entries,
    required this.summary,
    required this.isDatasetComplete,
    required this.generatedAt,
    required this.failure,
  });

  factory DriverStatementState.initial() {
    return DriverStatementState(
      isInitialized: false,
      isLoading: false,
      dateRange: DateTimeRange(
        start: DateTime.now().subtract(const Duration(days: 30)),
        end: DateTime.now(),
      ),
      selectedDriverId: null,
      selectedDriverName: null,
      entries: const <DriverStatementEntry>[],
      summary: null,
      isDatasetComplete: true,
      generatedAt: null,
      failure: null,
    );
  }

  final bool isInitialized;
  final bool isLoading;
  final DateTimeRange dateRange;
  final String? selectedDriverId;
  final String? selectedDriverName;
  final List<DriverStatementEntry> entries;
  final DriverStatementSummary? summary;
  final bool isDatasetComplete;
  final DateTime? generatedAt;
  final DriverStatementFailure? failure;

  bool get hasSelectedDriver =>
      selectedDriverId != null && selectedDriverId!.trim().isNotEmpty;

  bool get hasActiveFilters {
    final defaultStart = DateTime.now().subtract(const Duration(days: 30));
    final defaultEnd = DateTime.now();
    return !DateUtils.isSameDay(dateRange.start, defaultStart) ||
        !DateUtils.isSameDay(dateRange.end, defaultEnd);
  }

  DriverStatementState copyWith({
    bool? isInitialized,
    bool? isLoading,
    DateTimeRange? dateRange,
    String? selectedDriverId,
    bool clearSelectedDriverId = false,
    String? selectedDriverName,
    bool clearSelectedDriverName = false,
    List<DriverStatementEntry>? entries,
    DriverStatementSummary? summary,
    bool clearSummary = false,
    bool? isDatasetComplete,
    DateTime? generatedAt,
    bool clearGeneratedAt = false,
    DriverStatementFailure? failure,
  }) {
    return DriverStatementState(
      isInitialized: isInitialized ?? this.isInitialized,
      isLoading: isLoading ?? this.isLoading,
      dateRange: dateRange ?? this.dateRange,
      selectedDriverId: clearSelectedDriverId
          ? null
          : selectedDriverId ?? this.selectedDriverId,
      selectedDriverName: clearSelectedDriverName
          ? null
          : selectedDriverName ?? this.selectedDriverName,
      entries: entries ?? this.entries,
      summary: clearSummary ? null : summary ?? this.summary,
      isDatasetComplete: isDatasetComplete ?? this.isDatasetComplete,
      generatedAt: clearGeneratedAt ? null : generatedAt ?? this.generatedAt,
      failure: failure,
    );
  }
}

class DriverStatementController extends StateNotifier<DriverStatementState> {
  DriverStatementController(this._getDriverStatementPage)
    : super(DriverStatementState.initial());

  static const int maxDatasetRecords = 5000;

  final GetDriverStatementPage _getDriverStatementPage;

  Future<void> initialize() async {
    if (state.isInitialized) {
      return;
    }
    state = state.copyWith(isInitialized: true);
  }

  Future<void> selectDriver({
    required String driverId,
    required String driverName,
  }) async {
    state = state.copyWith(
      selectedDriverId: driverId,
      selectedDriverName: driverName,
      failure: null,
    );
    await load();
  }

  Future<void> clearSelectedDriver() async {
    state = state.copyWith(
      clearSelectedDriverId: true,
      clearSelectedDriverName: true,
      entries: const <DriverStatementEntry>[],
      clearSummary: true,
      isDatasetComplete: true,
      clearGeneratedAt: true,
      failure: null,
    );
  }

  Future<void> applyFilters({
    required DateTimeRange dateRange,
  }) async {
    state = state.copyWith(dateRange: dateRange, failure: null);
    await load();
  }

  Future<void> resetFilters() async {
    state = state.copyWith(
      dateRange: DateTimeRange(
        start: DateTime.now().subtract(const Duration(days: 30)),
        end: DateTime.now(),
      ),
      failure: null,
    );
    await load();
  }

  Future<void> load() async {
    if (!state.hasSelectedDriver) {
      return;
    }
    developer.log(
      'A carregar extrato do motorista.',
      name: 'DriverStatementController',
      error: {'driverId': state.selectedDriverId},
    );
    state = state.copyWith(
      isLoading: true,
      entries: const <DriverStatementEntry>[],
      clearSummary: true,
      isDatasetComplete: true,
      clearGeneratedAt: true,
      failure: null,
    );
    try {
      final page = await _getDriverStatementPage(
        DriverStatementQuery(
          driverId: state.selectedDriverId!,
          driverName: state.selectedDriverName ?? state.selectedDriverId!,
          dateRange: ReportDateRange(
            start: state.dateRange.start,
            end: state.dateRange.end,
          ),
        ),
        maxRecords: maxDatasetRecords,
      );
      _consume(page);
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao carregar extrato do motorista.',
        name: 'DriverStatementController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoading: false,
        failure: DriverStatementFailure.loadFailed,
      );
    }
  }

  void _consume(DriverStatementPage page) {
    state = state.copyWith(
      isLoading: false,
      entries: page.entries,
      summary: page.summary,
      isDatasetComplete: page.isComplete,
      generatedAt: page.generatedAt,
      failure: null,
    );
  }
}

final driverStatementControllerProvider =
    StateNotifierProvider<DriverStatementController, DriverStatementState>((
      ref,
    ) {
      return DriverStatementController(
        ref.watch(getDriverStatementPageProvider),
      )..initialize();
    });
