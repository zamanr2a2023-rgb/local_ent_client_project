import '../entities/auth_status.dart';
import '../entities/profile_role.dart';

abstract class AuthRepository {
  Future<AuthStatus> fetchStatus();

  Stream<AuthStatus> watchStatus();

  Future<ProfileRole> fetchProfileRole();

  String? currentUserId();

  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<void> sendPasswordResetEmail({required String email});
}
