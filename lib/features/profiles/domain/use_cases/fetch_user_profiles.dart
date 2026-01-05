import 'dart:developer';

import '../entities/user_profile.dart';
import '../repositories/user_repository.dart';

class FetchUserProfilesUseCase {
  FetchUserProfilesUseCase(this._repository);

  final UserRepository _repository;

  Future<List<UserProfile>> execute() async {
    log('Fetching user profiles.', name: 'FetchUserProfilesUseCase');
    return _repository.fetchUserProfiles();
  }
}
