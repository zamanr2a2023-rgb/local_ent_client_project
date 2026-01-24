import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/reports_repository.dart';
import '../usecases/export_reports_csv.dart';
import '../usecases/get_reports.dart';
import '../usecases/get_reports_status.dart';

final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  throw UnimplementedError('ReportsRepository deve ser fornecido.');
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
