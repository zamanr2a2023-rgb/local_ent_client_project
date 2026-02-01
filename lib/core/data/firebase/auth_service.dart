import 'dart:developer' as developer;

import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService(this._auth);

  final FirebaseAuth _auth;

  Stream<User?> authStateChanges() {
    developer.log(
      'A observar mudanças de autenticação.',
      name: 'AuthService',
    );
    return _auth.authStateChanges().map((user) {
      developer.log(
        'Auth state changed: ${user?.uid ?? 'null'}',
        name: 'AuthService',
      );
      return user;
    });
  }

  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    developer.log(
      'A iniciar sessão com email.',
      name: 'AuthService',
    );
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    developer.log(
      'A terminar sessão.',
      name: 'AuthService',
    );
    await _auth.signOut();
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    developer.log(
      'A enviar email de recuperação.',
      name: 'AuthService',
    );
    await _auth.sendPasswordResetEmail(email: email);
  }

  User? currentUser() {
    developer.log(
      'A obter utilizador autenticado atual.',
      name: 'AuthService',
    );
    return _auth.currentUser;
  }

  Future<IdTokenResult> getIdTokenResult(User user) async {
    developer.log(
      'A carregar claims do token de autenticação.',
      name: 'AuthService',
    );
    return user.getIdTokenResult();
  }
}
