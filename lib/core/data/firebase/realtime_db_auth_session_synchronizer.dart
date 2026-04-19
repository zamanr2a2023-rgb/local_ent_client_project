import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

import 'auth_service.dart';

class RealtimeDbAuthSessionSynchronizer {
  RealtimeDbAuthSessionSynchronizer(this._authService, this._database);

  final AuthService _authService;
  final FirebaseDatabase _database;

  Future<bool> synchronizeIfAuthenticated({required String reason}) async {
    final user = _authService.currentUser();
    final uid = user?.uid.trim();
    if (user == null || uid == null || uid.isEmpty) {
      debugPrint(
        'RealtimeDbAuthSessionSynchronizer: sem utilizador autenticado. '
        'Sincronização RTDB ignorada ($reason).',
      );
      return false;
    }
    final token = await _authService.getIdToken(user, forceRefresh: true);
    final hasToken = token?.trim().isNotEmpty ?? false;
    if (!hasToken) {
      debugPrint(
        'RealtimeDbAuthSessionSynchronizer: token vazio após refresh. '
        'Sincronização RTDB abortada ($reason, uid=$uid).',
      );
      return false;
    }
    debugPrint(
      'RealtimeDbAuthSessionSynchronizer: a reciclar ligação RTDB '
      'após autenticação ($reason, uid=$uid).',
    );
    await _database.goOffline();
    await _database.goOnline();
    return true;
  }
}
