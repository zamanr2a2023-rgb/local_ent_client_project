import '../../domain/services/report_csv_share_service.dart';
import 'report_csv_share_service_stub.dart'
    if (dart.library.io) 'report_csv_share_service_io.dart'
    as implementation;

ReportCsvShareService createReportCsvShareService() {
  return implementation.buildReportCsvShareService();
}
