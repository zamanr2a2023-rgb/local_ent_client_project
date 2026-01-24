import 'dart:developer' as developer;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class AdminUserAuthService {
  AdminUserAuthService(this._options);

  static const String _appName = 'adminUserCreator';

  final FirebaseOptions _options;
  FirebaseAuth? _auth;

  Future<UserCredential> createUser({
    required String email,
    required String password,
  }) async {
    developer.log(
      'A criar utilizador de autenticação para $email.',
      name: 'AdminUserAuthService',
    );
    final auth = await _resolveAuth();
    final credential = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await auth.signOut();
    return credential;
  }

  Future<FirebaseAuth> _resolveAuth() async {
    if (_auth != null) {
      return _auth!;
    }
    FirebaseApp app;
    try {
      app = Firebase.app(_appName);
    } catch (_) {
      developer.log(
        'A inicializar app secundária de autenticação.',
        name: 'AdminUserAuthService',
      );
      app = await Firebase.initializeApp(
        name: _appName,
        options: _options,
      );
    }
    _auth = FirebaseAuth.instanceFor(app: app);
    return _auth!;
  }
}
