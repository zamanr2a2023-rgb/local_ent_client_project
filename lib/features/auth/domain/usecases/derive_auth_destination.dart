import '../entities/auth_destination.dart';
import '../entities/auth_status.dart';
import '../entities/profile_role.dart';

class DeriveAuthDestination {
  const DeriveAuthDestination();

  AuthDestination call(AuthStatus status) {
    if (!status.isAvailable) {
      return AuthDestination.unauthenticated;
    }

    return _mapRole(status.role);
  }

  AuthDestination _mapRole(ProfileRole role) {
    switch (role) {
      case ProfileRole.client:
        return AuthDestination.client;
      case ProfileRole.driver:
        return AuthDestination.driver;
      case ProfileRole.manager:
        return AuthDestination.manager;
      case ProfileRole.admin:
        return AuthDestination.admin;
    }
  }
}
