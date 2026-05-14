import 'dart:developer' as developer;
import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/share_anchor_bounds.dart';
import '../../application/providers/reports_domain_providers.dart';
import '../../domain/entities/report_export_document.dart';
import '../../domain/entities/report_export_file_outcome.dart';
import '../../domain/entities/report_export_format.dart';

enum ReportExportStatus {
  idle,
  exporting,
  success,
  error,
}

class ReportExportState {
  const ReportExportState({
    required this.status,
    required this.lastOutcome,
  });

  const ReportExportState.idle()
    : this(status: ReportExportStatus.idle, lastOutcome: null);

  final ReportExportStatus status;
  final ReportExportFileOutcome? lastOutcome;

  bool get isExporting => status == ReportExportStatus.exporting;
  bool get hasError => status == ReportExportStatus.error;
}

class ReportExportController extends StateNotifier<ReportExportState> {
  ReportExportController(this._ref) : super(const ReportExportState.idle());

  final Ref _ref;

  Future<void> exportDocument({
    required ReportExportDocument document,
    required ReportExportFormat format,
    ShareAnchorBounds? shareAnchorBounds,
    String? subject,
    String? text,
  }) async {
    if (state.isExporting) {
      return;
    }
    state = const ReportExportState(
      status: ReportExportStatus.exporting,
      lastOutcome: null,
    );
    try {
      final serializer = switch (format) {
        ReportExportFormat.csv => _ref.read(reportCsvSerializerProvider),
        ReportExportFormat.xlsx => _ref.read(reportXlsxSerializerProvider),
      };
      final rowCount =
          document.rows.length +
          document.sections.fold<int>(
            0,
            (total, section) => total + section.rows.length,
          );
      developer.log(
        'A preparar exportação em isolate.',
        name: 'ReportExportController',
        error: {
          'format': format.name,
          'rowCount': rowCount,
          'sectionCount': document.sections.length,
        },
      );
      final bytes = await Isolate.run(() => serializer(document));
      final fileExtension = format == ReportExportFormat.csv ? 'csv' : 'xlsx';
      final mimeType = format == ReportExportFormat.csv
          ? 'text/csv'
          : 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      final outcome = await _ref
          .read(reportExportFileServiceProvider)
          .exportFile(
            bytes: bytes,
            baseFileName: document.baseFileName,
            fileExtension: fileExtension,
            mimeType: mimeType,
            subject: subject ?? document.title,
            text: text,
            shareAnchorBounds: shareAnchorBounds,
          );
      developer.log(
        'Exportação concluída.',
        name: 'ReportExportController',
        error: {'format': format.name, 'outcome': outcome.name},
      );
      state = ReportExportState(
        status: outcome == ReportExportFileOutcome.failed
            ? ReportExportStatus.error
            : ReportExportStatus.success,
        lastOutcome: outcome,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao exportar documento de relatório.',
        name: 'ReportExportController',
        error: error,
        stackTrace: stackTrace,
      );
      state = const ReportExportState(
        status: ReportExportStatus.error,
        lastOutcome: ReportExportFileOutcome.failed,
      );
    }
  }

  void clear() {
    state = const ReportExportState.idle();
  }
}

final reportExportControllerProvider =
    StateNotifierProvider<ReportExportController, ReportExportState>((ref) {
      return ReportExportController(ref);
    });
