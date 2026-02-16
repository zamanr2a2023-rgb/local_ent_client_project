import '../entities/auth_destination.dart';
import '../entities/profile_role.dart';
import '../repositories/auth_repository.dart';

class ResolveAuthDestination {
  final AuthRepository repository;

  const ResolveAuthDestination(this.repository);

  Future<AuthDestination> call() async {
    final status = await repository.fetchStatus();
    if (!status.isAvailable) {
      return AuthDestination.unauthenticated;
    }

    final role = await repository.fetchProfileRole();
    return _mapRole(role);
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
