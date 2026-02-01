import '../../domain/entities/report_trip_query.dart';
import 'report_trip_record.dart';

class ReportTripPage {
  const ReportTripPage({
    required this.records,
    required this.nextCursor,
  });

  final List<ReportTripRecord> records;
  final ReportTripCursor? nextCursor;
}
