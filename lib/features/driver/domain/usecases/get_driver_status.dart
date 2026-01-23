import '../entities/driver_status.dart';
import '../repositories/driver_repository.dart';

class GetDriverStatus {
  final DriverRepository repository;

  const GetDriverStatus(this.repository);

  Future<DriverStatus> call() {
    return repository.fetchStatus();
  }
}
