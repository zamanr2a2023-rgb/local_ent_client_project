import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/presentation/providers/display_currency_controller.dart';
import '../../../../core/domain/entities/share_anchor_bounds.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../currency/application/providers/currency_fx_domain_providers.dart';
import '../../application/providers/reports_domain_providers.dart';
import '../../domain/entities/report_query.dart';
import '../../domain/entities/report_type.dart';
import '../../domain/entities/report_csv_share_outcome.dart';

enum ReportsExportStatus {
  idle,
  loading,
  fallbackReady,
  error,
}

class ReportsExportState {
  const ReportsExportState._({
    required this.status,
    this.fallbackCsv,
  });

  const ReportsExportState.idle() : this._(status: ReportsExportStatus.idle);

  const ReportsExportState.loading()
    : this._(status: ReportsExportStatus.loading);

  const ReportsExportState.fallbackReady(String csv)
    : this._(
        status: ReportsExportStatus.fallbackReady,
        fallbackCsv: csv,
      );

  const ReportsExportState.error() : this._(status: ReportsExportStatus.error);

  final ReportsExportStatus status;
  final String? fallbackCsv;

  bool get isLoading => status == ReportsExportStatus.loading;
  bool get hasError => status == ReportsExportStatus.error;
}

class ReportsExportController extends StateNotifier<ReportsExportState> {
  ReportsExportController(this._ref) : super(const ReportsExportState.idle());

  final Ref _ref;

  Future<void> export(
    ReportQuery query, {
    required String locale,
    ShareAnchorBounds? shareAnchorBounds,
    String? shareSubject,
    String? shareText,
  }) async {
    if (state.isLoading) {
      return;
    }
    developer.log(
      'A iniciar exportação CSV.',
      name: 'ReportsExportController',
    );
    state = const ReportsExportState.loading();
    try {
      final displayCurrency =
          _ref.read(displayCurrencyControllerProvider).valueOrNull ??
          CurrencyCode.cve;
      final fxSnapshot = _ref.read(currencyFxSnapshotProvider).valueOrNull;
      final csv = await _ref.read(exportReportsCsvProvider)(
        query,
        locale: locale,
        displayCurrency: displayCurrency,
        cveToEur: fxSnapshot?.config?.cveToEur,
        cveToUsd: fxSnapshot?.config?.cveToUsd,
      );
      final shareOutcome = await _ref
          .read(reportCsvShareServiceProvider)
          .shareCsv(
            csvContent: csv,
            baseFileName: _buildBaseFileName(query.type),
            subject: shareSubject,
            text: shareText,
            shareAnchorBounds: shareAnchorBounds,
          );
      developer.log(
        'Exportação CSV concluída com outcome ${shareOutcome.name}.',
        name: 'ReportsExportController',
      );
      switch (shareOutcome) {
        case ReportCsvShareOutcome.fallbackRequired:
          state = ReportsExportState.fallbackReady(csv);
          return;
        case ReportCsvShareOutcome.failed:
          state = const ReportsExportState.error();
          return;
        case ReportCsvShareOutcome.shared:
        case ReportCsvShareOutcome.sharedUnknown:
        case ReportCsvShareOutcome.dismissed:
          state = const ReportsExportState.idle();
          return;
      }
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao exportar CSV.',
        name: 'ReportsExportController',
        error: error,
        stackTrace: stackTrace,
      );
      state = const ReportsExportState.error();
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

String _buildBaseFileName(ReportType reportType) {
  switch (reportType) {
    case ReportType.client:
      return 'relatorios-cliente';
    case ReportType.driver:
      return 'relatorios-motorista';
    case ReportType.vehicle:
      return 'relatorios-viatura';
    case ReportType.period:
      return 'relatorios-periodo';
  }
}
