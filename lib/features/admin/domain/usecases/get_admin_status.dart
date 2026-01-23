import '../entities/admin_status.dart';
import '../repositories/admin_repository.dart';

class GetAdminStatus {
  final AdminRepository repository;

  const GetAdminStatus(this.repository);

  Future<AdminStatus> call() {
    return repository.fetchStatus();
  }
}
