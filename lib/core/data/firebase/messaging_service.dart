import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class MessagingService {
  MessagingService(this._messaging);

  final FirebaseMessaging _messaging;

  Future<String?> registerToken(
    Future<void> Function(String token) onRegister,
  ) async {
    debugPrint('MessagingService: a obter token de push.');
    final token = await _messaging.getToken();
    if (token == null) {
      debugPrint('MessagingService: token indisponível.');
      return null;
    }

    debugPrint('MessagingService: token recebido, a registar.');
    await onRegister(token);
    return token;
  }

  StreamSubscription<String> listenTokenRefresh(
    Future<void> Function(String token) onRefresh,
  ) {
    debugPrint('MessagingService: a escutar renovações de token.');
    return _messaging.onTokenRefresh.listen((token) async {
      debugPrint('MessagingService: token atualizado.');
      await onRefresh(token);
    });
  }
}
