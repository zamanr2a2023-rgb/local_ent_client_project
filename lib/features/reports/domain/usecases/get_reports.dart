import '../entities/report_query.dart';
import '../entities/report_result.dart';
import '../repositories/reports_repository.dart';

class GetReports {
  GetReports(this.repository);

  final ReportsRepository repository;

  Future<ReportResult> call(ReportQuery query) {
    return repository.fetchReport(query);
  }
}
