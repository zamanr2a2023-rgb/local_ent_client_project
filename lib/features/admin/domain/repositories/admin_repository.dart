import '../entities/admin_status.dart';

abstract class AdminRepository {
  Future<AdminStatus> fetchStatus();
}
