import '../entities/user_account.dart';

abstract class AuthRepository {
  Future<UserAccount> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();

  UserAccount? getCurrentUser();
}
