import '../entities/user_profile.dart';
import '../repositories/user_profile_repository.dart';

class GetUserProfile {
  final UserProfileRepository repository;

  const GetUserProfile(this.repository);

  Future<UserProfile?> call(String uid) {
    return repository.fetchProfile(uid);
  }
}
