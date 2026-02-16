import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/user_profile_repository.dart';
import '../../domain/usecases/get_user_profile.dart';

final userProfileRepositoryProvider = Provider<UserProfileRepository>((ref) {
  throw UnimplementedError('UserProfileRepository deve ser fornecido.');
});

final getUserProfileProvider = Provider<GetUserProfile>((ref) {
  return GetUserProfile(ref.watch(userProfileRepositoryProvider));
});
