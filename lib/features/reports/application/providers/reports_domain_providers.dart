import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/reports_repository.dart';
import '../../domain/services/report_csv_share_service.dart';
import '../../domain/usecases/export_reports_csv.dart';
import '../../domain/usecases/get_reports.dart';
import '../../domain/usecases/get_reports_status.dart';

final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  throw UnimplementedError('ReportsRepository deve ser fornecido.');
});

final reportCsvShareServiceProvider = Provider<ReportCsvShareService>((ref) {
  throw UnimplementedError('ReportCsvShareService deve ser fornecido.');
});

final getReportsStatusProvider = Provider<GetReportsStatus>((ref) {
  return GetReportsStatus(ref.watch(reportsRepositoryProvider));
});

final getReportsProvider = Provider<GetReports>((ref) {
  return GetReports(ref.watch(reportsRepositoryProvider));
});

final exportReportsCsvProvider = Provider<ExportReportsCsv>((ref) {
  return ExportReportsCsv(ref.watch(reportsRepositoryProvider));
});
