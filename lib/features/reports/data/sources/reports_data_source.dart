import '../models/report_trip_record.dart';

abstract class ReportsDataSource {
  Future<List<ReportTripRecord>> fetchTripRecords();
}
