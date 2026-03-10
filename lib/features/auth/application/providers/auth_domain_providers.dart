import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/change_password.dart';
import '../../domain/usecases/get_current_user_email.dart';
import '../../domain/usecases/get_current_user_id.dart';
import '../../domain/usecases/get_auth_status.dart';
import '../../domain/usecases/get_manager_permissions.dart';
import '../../domain/usecases/get_profile_role.dart';
import '../../domain/usecases/derive_auth_destination.dart';
import '../../domain/usecases/resolve_auth_destination.dart';
import '../../domain/usecases/request_password_help.dart';
import '../../domain/usecases/sign_in_with_email_password.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/watch_auth_status.dart';
import '../../domain/usecases/logout_user.dart';
import '../../../driver/application/providers/driver_domain_providers.dart';
import '../../../notifications/application/providers/notification_domain_providers.dart';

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

final getCurrentUserIdProvider = Provider<GetCurrentUserId>((ref) {
  return GetCurrentUserId(ref.watch(authRepositoryProvider));
});

final getCurrentUserEmailProvider = Provider<GetCurrentUserEmail>((ref) {
  return GetCurrentUserEmail(ref.watch(authRepositoryProvider));
});

final getManagerPermissionsProvider = Provider<GetManagerPermissions>((ref) {
  return GetManagerPermissions(ref.watch(authRepositoryProvider));
});

final deriveAuthDestinationProvider = Provider<DeriveAuthDestination>((ref) {
  return const DeriveAuthDestination();
});

final resolveAuthDestinationProvider = Provider<ResolveAuthDestination>((ref) {
  return ResolveAuthDestination(ref.watch(authRepositoryProvider));
});

final signInWithEmailPasswordProvider = Provider<SignInWithEmailPassword>((
  ref,
) {
  return SignInWithEmailPassword(ref.watch(authRepositoryProvider));
});

final signOutProvider = Provider<SignOut>((ref) {
  return SignOut(ref.watch(authRepositoryProvider));
});

final logoutUserProvider = Provider<LogoutUser>((ref) {
  return LogoutUser(
    signOut: ref.watch(signOutProvider),
    getProfileRole: ref.watch(getProfileRoleProvider),
    getCurrentUserId: ref.watch(getCurrentUserIdProvider),
    cleanupDriverSession: ref.watch(cleanupDriverSessionProvider),
    removeNotificationToken: ref.watch(removeNotificationTokenProvider),
  );
});

final changePasswordProvider = Provider<ChangePassword>((ref) {
  return ChangePassword(ref.watch(authRepositoryProvider));
});

final requestPasswordHelpProvider = Provider<RequestPasswordHelp>((ref) {
  return RequestPasswordHelp(ref.watch(authRepositoryProvider));
});
