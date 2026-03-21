import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';

import '../../../../core/domain/entities/share_anchor_bounds.dart';
import '../../domain/entities/report_export_file_outcome.dart';
import '../../domain/services/report_export_file_service.dart';

ReportExportFileService buildReportExportFileService() {
  return const _FallbackReportExportFileService();
}

class _FallbackReportExportFileService implements ReportExportFileService {
  const _FallbackReportExportFileService();

  @override
  Future<ReportExportFileOutcome> exportFile({
    required Uint8List bytes,
    required String baseFileName,
    required String fileExtension,
    required String mimeType,
    String? subject,
    String? text,
    ShareAnchorBounds? shareAnchorBounds,
  }) async {
    try {
      await FileSaver.instance.saveFile(
        name: baseFileName,
        bytes: bytes,
        fileExtension: fileExtension,
        mimeType: MimeType.custom,
        customMimeType: mimeType,
      );
      developer.log(
        'Relatório exportado com FileSaver fallback.',
        name: 'ReportExportFileService',
        error: {'fileExtension': fileExtension, 'baseFileName': baseFileName},
      );
      return ReportExportFileOutcome.saved;
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao exportar relatório com FileSaver fallback.',
        name: 'ReportExportFileService',
        error: error,
        stackTrace: stackTrace,
      );
      return ReportExportFileOutcome.failed;
    }
  }
}
