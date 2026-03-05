import '../../../../core/domain/value_objects/money.dart';
import '../entities/report_query.dart';
import '../entities/report_result.dart';
import '../entities/reports_status.dart';

abstract class ReportsRepository {
  Future<ReportsStatus> fetchStatus();
  Future<ReportResult> fetchReport(ReportQuery query);
  Future<String> exportReportCsv(
    ReportQuery query, {
    required String locale,
    required CurrencyCode displayCurrency,
    required String? cveToEur,
    required String? cveToUsd,
  });
}
