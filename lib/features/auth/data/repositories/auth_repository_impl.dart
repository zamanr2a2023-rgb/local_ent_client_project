import 'dart:developer' as developer;

import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/data/firebase/auth_service.dart';
import '../../domain/entities/auth_status.dart';
import '../../domain/entities/profile_role.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._authService);

  final AuthService _authService;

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
  Stream<AuthStatus> watchStatus() {
    return _authService.authStateChanges().map(_mapUserToStatus);
  }

  @override
  Future<ProfileRole> fetchProfileRole() async {
    developer.log(
      'A carregar papel do perfil autenticado.',
      name: 'AuthRepositoryImpl',
    );
    return ProfileRole.client;
  }

  AuthStatus _mapUserToStatus(User? user) {
    final status = AuthStatus(
      isAvailable: user != null,
      role: ProfileRole.client,
    );
    developer.log(
      'Auth state changed: ${user?.uid ?? 'null'}',
      name: 'AuthService',
    );
    return status;
  }
}
