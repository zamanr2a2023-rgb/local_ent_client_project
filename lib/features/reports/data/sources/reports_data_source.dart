import '../../domain/entities/report_trip_query.dart';
import '../models/report_trip_page.dart';

abstract class ReportsDataSource {
  Future<ReportTripPage> fetchTripRecords(ReportTripQuery query);
}
