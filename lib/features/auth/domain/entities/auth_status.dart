import 'profile_role.dart';

class AuthStatus {
  final bool isAvailable;
  final ProfileRole role;

  const AuthStatus({
    required this.isAvailable,
    required this.role,
  });
}
