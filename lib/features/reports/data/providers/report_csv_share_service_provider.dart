import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/services/report_csv_share_service.dart';
import '../services/report_csv_share_service_factory.dart';

final reportCsvShareServiceImplementationProvider =
    Provider<ReportCsvShareService>((ref) {
      return createReportCsvShareService();
    });
