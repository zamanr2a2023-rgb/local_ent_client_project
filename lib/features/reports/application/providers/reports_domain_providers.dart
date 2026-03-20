import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/reports_repository.dart';
import '../../domain/repositories/client_statement_repository.dart';
import '../../domain/repositories/trip_explorer_repository.dart';
import '../../domain/services/report_csv_share_service.dart';
import '../../domain/usecases/get_client_statement_page.dart';
import '../../domain/usecases/get_client_statement_reconciliation.dart';
import '../../domain/usecases/export_reports_csv.dart';
import '../../domain/usecases/get_reports.dart';
import '../../domain/usecases/get_reports_status.dart';
import '../../domain/usecases/get_trip_explorer_page.dart';

final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  throw UnimplementedError('ReportsRepository deve ser fornecido.');
});

final reportCsvShareServiceProvider = Provider<ReportCsvShareService>((ref) {
  throw UnimplementedError('ReportCsvShareService deve ser fornecido.');
});

final tripExplorerRepositoryProvider = Provider<TripExplorerRepository>((ref) {
  throw UnimplementedError('TripExplorerRepository deve ser fornecido.');
});

final clientStatementRepositoryProvider = Provider<ClientStatementRepository>((
  ref,
) {
  throw UnimplementedError('ClientStatementRepository deve ser fornecido.');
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

final getTripExplorerPageProvider = Provider<GetTripExplorerPage>((ref) {
  return GetTripExplorerPage(ref.watch(tripExplorerRepositoryProvider));
});

final getClientStatementPageProvider = Provider<GetClientStatementPage>((ref) {
  return GetClientStatementPage(ref.watch(clientStatementRepositoryProvider));
});

final getClientStatementReconciliationProvider =
    Provider<GetClientStatementReconciliation>((ref) {
      return GetClientStatementReconciliation(
        ref.watch(clientStatementRepositoryProvider),
      );
    });
