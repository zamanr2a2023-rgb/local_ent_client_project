import '../../../../core/domain/entities/share_anchor_bounds.dart';
import '../entities/report_csv_share_outcome.dart';

abstract class ReportCsvShareService {
  Future<ReportCsvShareOutcome> shareCsv({
    required String csvContent,
    required String baseFileName,
    String? subject,
    String? text,
    ShareAnchorBounds? shareAnchorBounds,
  });
}
