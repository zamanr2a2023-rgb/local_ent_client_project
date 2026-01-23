import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/auth_repository.dart';
import '../usecases/get_auth_status.dart';
import '../usecases/get_profile_role.dart';
import '../usecases/resolve_auth_destination.dart';
import '../usecases/watch_auth_status.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  throw UnimplementedError('AuthRepository deve ser fornecido.');
});

final getAuthStatusProvider = Provider<GetAuthStatus>((ref) {
  return GetAuthStatus(ref.watch(authRepositoryProvider));
});

final watchAuthStatusProvider = Provider<WatchAuthStatus>((ref) {
  return WatchAuthStatus(ref.watch(authRepositoryProvider));
});

final getProfileRoleProvider = Provider<GetProfileRole>((ref) {
  return GetProfileRole(ref.watch(authRepositoryProvider));
});

final resolveAuthDestinationProvider = Provider<ResolveAuthDestination>((ref) {
  return ResolveAuthDestination(ref.watch(authRepositoryProvider));
});
