import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/report_query.dart';
import '../../application/providers/reports_domain_providers.dart';

class ReportsExportState {
  const ReportsExportState({
    required this.isLoading,
    this.csv,
    required this.hasError,
  });

  const ReportsExportState.idle()
    : isLoading = false,
      csv = null,
      hasError = false;

  final bool isLoading;
  final String? csv;
  final bool hasError;

  ReportsExportState copyWith({
    bool? isLoading,
    String? csv,
    bool? hasError,
  }) {
    return ReportsExportState(
      isLoading: isLoading ?? this.isLoading,
      csv: csv,
      hasError: hasError ?? this.hasError,
    );
  }
}

class ReportsExportController extends StateNotifier<ReportsExportState> {
  ReportsExportController(this._ref) : super(const ReportsExportState.idle());

  final Ref _ref;

  Future<void> export(ReportQuery query, {required String locale}) async {
    if (state.isLoading) {
      return;
    }
    developer.log(
      'A iniciar exportação CSV.',
      name: 'ReportsExportController',
    );
    state = state.copyWith(isLoading: true, hasError: false, csv: null);
    try {
      final csv = await _ref.read(exportReportsCsvProvider)(
        query,
        locale: locale,
      );
      state = state.copyWith(isLoading: false, csv: csv, hasError: false);
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao exportar CSV.',
        name: 'ReportsExportController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoading: false,
        hasError: true,
      );
    }
  }

  void clear() {
    state = const ReportsExportState.idle();
  }
}

final reportsExportControllerProvider =
    StateNotifierProvider<ReportsExportController, ReportsExportState>((ref) {
      return ReportsExportController(ref);
    });
