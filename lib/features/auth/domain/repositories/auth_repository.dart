import '../entities/user_account.dart';

abstract class AuthRepository {
  Future<UserAccount> signIn({
    required String id,
    required String name,
    required UserRole role,
  });

  Future<void> signOut();
}
