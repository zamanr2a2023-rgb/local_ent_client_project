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

  Future<void> reauthenticateWithEmailPassword({
    required String email,
    required String password,
  }) async {
    developer.log(
      'A reautenticar utilizador com credenciais email/password.',
      name: 'AuthService',
    );
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Utilizador não autenticado.',
      );
    }
    final credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );
    await user.reauthenticateWithCredential(credential);
  }

  Future<void> updatePassword({
    required String newPassword,
  }) async {
    developer.log(
      'A atualizar palavra-passe do utilizador autenticado.',
      name: 'AuthService',
    );
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Utilizador não autenticado.',
      );
    }
    await user.updatePassword(newPassword);
  }

  User? currentUser() {
    developer.log(
      'A obter utilizador autenticado atual.',
      name: 'AuthService',
    );
    return _auth.currentUser;
  }

  Future<IdTokenResult> getIdTokenResult(
    User user, {
    bool forceRefresh = false,
  }) async {
    developer.log(
      'A carregar claims do token de autenticação (forceRefresh=$forceRefresh).',
      name: 'AuthService',
    );
    return user.getIdTokenResult(forceRefresh);
  }

  Future<String?> getIdToken(
    User user, {
    bool forceRefresh = false,
  }) async {
    developer.log(
      'A carregar token de autenticação para Cloud Functions '
      '(forceRefresh=$forceRefresh).',
      name: 'AuthService',
    );
    return user.getIdToken(forceRefresh);
  }
}
