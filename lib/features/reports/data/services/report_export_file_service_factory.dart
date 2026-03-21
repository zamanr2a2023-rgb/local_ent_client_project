import '../../domain/services/report_export_file_service.dart';
import 'report_export_file_service_stub.dart'
    if (dart.library.io) 'report_export_file_service_io.dart'
    as implementation;

ReportExportFileService createReportExportFileService() {
  return implementation.buildReportExportFileService();
}
