import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../serializers/report_csv_serializer.dart';
import '../serializers/report_xlsx_serializer.dart';

final reportCsvSerializerImplementationProvider = Provider<ReportCsvSerializer>(
  (
    ref,
  ) {
    return ReportCsvSerializer();
  },
);

final reportXlsxSerializerImplementationProvider =
    Provider<ReportXlsxSerializer>((ref) {
      return ReportXlsxSerializer();
    });
