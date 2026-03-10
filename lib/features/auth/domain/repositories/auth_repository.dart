import '../entities/auth_status.dart';
import '../entities/manager_permissions_snapshot.dart';
import '../entities/password_help_request_result.dart';
import '../entities/profile_role.dart';

abstract class AuthRepository {
  Future<AuthStatus> fetchStatus();

  Stream<AuthStatus> watchStatus();

  Future<ProfileRole> fetchProfileRole();

  String? currentUserId();

  String? currentUserEmail();

  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<ManagerPermissionsSnapshot> fetchManagerPermissions({
    bool forceRefresh = false,
  });

  Future<PasswordHelpRequestResult> requestPasswordHelp({
    required String emailOrLogin,
  });
}
