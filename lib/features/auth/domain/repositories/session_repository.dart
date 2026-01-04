import '../../../profiles/domain/entities/user_profile.dart';

abstract class SessionRepository {
  Future<UserProfile> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();

  Stream<UserProfile?> watchSession();
}
