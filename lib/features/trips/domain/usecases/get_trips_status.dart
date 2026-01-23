import '../entities/trips_status.dart';
import '../repositories/trips_repository.dart';

class GetTripsStatus {
  final TripsRepository repository;

  const GetTripsStatus(this.repository);

  Future<TripsStatus> call() {
    return repository.fetchStatus();
  }
}
