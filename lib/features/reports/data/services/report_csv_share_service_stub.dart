import 'dart:developer' as developer;

import '../../../../core/domain/entities/share_anchor_bounds.dart';
import '../../domain/entities/report_csv_share_outcome.dart';
import '../../domain/services/report_csv_share_service.dart';

ReportCsvShareService buildReportCsvShareService() {
  return const _FallbackOnlyReportCsvShareService();
}

class _FallbackOnlyReportCsvShareService implements ReportCsvShareService {
  const _FallbackOnlyReportCsvShareService();

  @override
  Future<ReportCsvShareOutcome> shareCsv({
    required String csvContent,
    required String baseFileName,
    String? subject,
    String? text,
    ShareAnchorBounds? shareAnchorBounds,
  }) async {
    developer.log(
      'Partilha nativa de CSV indisponível nesta plataforma; a usar fallback.',
      name: 'ReportCsvShareService',
    );
    return ReportCsvShareOutcome.fallbackRequired;
  }
}
