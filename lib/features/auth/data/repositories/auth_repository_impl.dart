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

  @override
  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    developer.log(
      'A iniciar sessão com email.',
      name: 'AuthRepositoryImpl',
    );
    await _authService.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> signOut() async {
    developer.log(
      'A terminar sessão.',
      name: 'AuthRepositoryImpl',
    );
    await _authService.signOut();
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    developer.log(
      'A enviar email de recuperação.',
      name: 'AuthRepositoryImpl',
    );
    await _authService.sendPasswordResetEmail(email: email);
  }

  AuthStatus _mapUserToStatus(User? user) {
    return AuthStatus(
      isAvailable: user != null,
      role: ProfileRole.client,
    );
  }
}
