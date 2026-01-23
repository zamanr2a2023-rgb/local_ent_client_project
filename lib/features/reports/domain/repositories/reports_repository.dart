import '../entities/reports_status.dart';

abstract class ReportsRepository {
  Future<ReportsStatus> fetchStatus();
}
