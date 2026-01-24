import '../entities/report_query.dart';
import '../repositories/reports_repository.dart';

class ExportReportsCsv {
  ExportReportsCsv(this.repository);

  final ReportsRepository repository;

  Future<String> call(ReportQuery query, {required String locale}) {
    return repository.exportReportCsv(query, locale: locale);
  }
}
