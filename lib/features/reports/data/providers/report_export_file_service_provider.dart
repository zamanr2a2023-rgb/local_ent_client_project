import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/services/report_export_file_service.dart';
import '../services/report_export_file_service_factory.dart';

final reportExportFileServiceImplementationProvider =
    Provider<ReportExportFileService>((ref) {
      return createReportExportFileService();
    });
