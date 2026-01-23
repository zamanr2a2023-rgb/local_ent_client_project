import 'dart:developer' as developer;

import '../../domain/entities/auth_status.dart';
import '../../domain/entities/profile_role.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  @override
  Future<AuthStatus> fetchStatus() async {
    developer.log(
      'A carregar estado de autenticação.',
      name: 'AuthRepositoryImpl',
    );
    return const AuthStatus(
      isAvailable: true,
      role: ProfileRole.client,
    );
  }

  @override
  Future<ProfileRole> fetchProfileRole() async {
    developer.log(
      'A carregar papel do perfil autenticado.',
      name: 'AuthRepositoryImpl',
    );
    return ProfileRole.client;
  }
}
