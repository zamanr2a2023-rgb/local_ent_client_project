import 'dart:typed_data';

import '../../../../core/domain/entities/share_anchor_bounds.dart';
import '../entities/report_export_file_outcome.dart';

abstract class ReportExportFileService {
  Future<ReportExportFileOutcome> exportFile({
    required Uint8List bytes,
    required String baseFileName,
    required String fileExtension,
    required String mimeType,
    String? subject,
    String? text,
    ShareAnchorBounds? shareAnchorBounds,
  });
}
