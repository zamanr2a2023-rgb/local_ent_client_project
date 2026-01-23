import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  AuthService(this._auth);

  final FirebaseAuth _auth;

  Stream<User?> authStateChanges() {
    debugPrint('AuthService: a observar mudanças de autenticação.');
    return _auth.authStateChanges();
  }

  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    debugPrint('AuthService: a iniciar sessão com email.');
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    debugPrint('AuthService: a terminar sessão.');
    await _auth.signOut();
  }
}
