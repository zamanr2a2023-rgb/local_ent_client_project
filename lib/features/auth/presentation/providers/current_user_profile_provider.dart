import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/user_profile.dart';
import '../../application/providers/auth_domain_providers.dart';
import '../../application/providers/user_profile_domain_providers.dart';

final currentUserProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final getCurrentUserId = ref.watch(getCurrentUserIdProvider);
  final userId = getCurrentUserId();
  if (userId == null) {
    developer.log(
      'Utilizador atual indisponível para carregar perfil.',
      name: 'CurrentUserProfileProvider',
    );
    return null;
  }
  final getUserProfile = ref.watch(getUserProfileProvider);
  return getUserProfile(userId);
});
