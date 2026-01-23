import '../entities/reports_status.dart';
import '../repositories/reports_repository.dart';

class GetReportsStatus {
  final ReportsRepository repository;

  const GetReportsStatus(this.repository);

  Future<ReportsStatus> call() {
    return repository.fetchStatus();
  }
}
