import '../entities/auth_status.dart';
import '../entities/profile_role.dart';

abstract class AuthRepository {
  Future<AuthStatus> fetchStatus();

  Stream<AuthStatus> watchStatus();

  Future<ProfileRole> fetchProfileRole();
}
