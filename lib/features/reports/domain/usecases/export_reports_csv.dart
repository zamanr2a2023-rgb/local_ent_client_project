import '../../../../core/domain/value_objects/money.dart';
import '../entities/report_query.dart';
import '../repositories/reports_repository.dart';

class ExportReportsCsv {
  ExportReportsCsv(this.repository);

  final ReportsRepository repository;

  Future<String> call(
    ReportQuery query, {
    required String locale,
    required CurrencyCode displayCurrency,
    required String? cveToEur,
    required String? cveToUsd,
  }) {
    return repository.exportReportCsv(
      query,
      locale: locale,
      displayCurrency: displayCurrency,
      cveToEur: cveToEur,
      cveToUsd: cveToUsd,
    );
  }
}
