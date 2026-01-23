import '../entities/auth_status.dart';

abstract class AuthRepository {
  Future<AuthStatus> fetchStatus();
}
