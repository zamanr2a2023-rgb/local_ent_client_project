import 'dart:developer';

import '../entities/user_profile.dart';
import '../repositories/user_repository.dart';

class FetchUserProfileUseCase {
  FetchUserProfileUseCase(this._repository);

  final UserRepository _repository;

  Future<UserProfile> execute(String userId) async {
    log('Fetching user profile for userId=$userId.',
        name: 'FetchUserProfileUseCase');
    return _repository.fetchUserProfile(userId: userId);
  }
}
