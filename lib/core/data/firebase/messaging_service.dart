import 'dart:async';
import 'dart:developer' as developer;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class MessagingService {
  MessagingService(this._messaging);

  final FirebaseMessaging _messaging;

  Future<String?> getToken() async {
    debugPrint('MessagingService: a obter token de push.');
    try {
      final token = await _messaging.getToken();
      if (token == null) {
        debugPrint('MessagingService: token indisponível.');
        return null;
      }
      debugPrint('MessagingService: token recebido.');
      return token;
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao obter token FCM. A app continuará sem push neste dispositivo.',
        name: 'MessagingService',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Stream<String> get onTokenRefresh {
    debugPrint('MessagingService: a disponibilizar renovações de token.');
    return _messaging.onTokenRefresh.map((token) {
      debugPrint('MessagingService: token atualizado.');
      return token;
    });
  }

  Stream<RemoteMessage> get onMessage {
    debugPrint('MessagingService: a escutar mensagens em primeiro plano.');
    return FirebaseMessaging.onMessage.map((message) {
      debugPrint(
        'MessagingService: mensagem recebida (${message.messageId ?? "sem ID"}).',
      );
      return message;
    });
  }

  Stream<RemoteMessage> get onMessageOpenedApp {
    debugPrint(
      'MessagingService: a escutar abertura da app a partir de notificação.',
    );
    return FirebaseMessaging.onMessageOpenedApp.map((message) {
      debugPrint(
        'MessagingService: notificação abriu a app '
        '(${message.messageId ?? "sem ID"}).',
      );
      return message;
    });
  }

  Future<RemoteMessage?> getInitialMessage() async {
    debugPrint(
      'MessagingService: a obter notificação responsável pelo arranque.',
    );
    final message = await _messaging.getInitialMessage();
    if (message == null) {
      debugPrint('MessagingService: arranque sem notificação pendente.');
      return null;
    }
    debugPrint(
      'MessagingService: arranque provocado por notificação '
      '(${message.messageId ?? "sem ID"}).',
    );
    return message;
  }

  Future<NotificationSettings> requestPermission() async {
    debugPrint('MessagingService: a pedir permissões de notificações.');
    final settings = await _messaging.requestPermission();
    debugPrint(
      'MessagingService: permissões = ${settings.authorizationStatus}.',
    );
    return settings;
  }

  Future<void> setForegroundPresentationOptions() async {
    debugPrint(
      'MessagingService: a configurar apresentação em primeiro plano.',
    );
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<String?> registerToken(
    Future<void> Function(String token) onRegister,
  ) async {
    final token = await getToken();
    if (token == null) {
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
    return onTokenRefresh.listen((token) async {
      await onRefresh(token);
    });
  }

  Future<void> deleteToken() async {
    debugPrint('MessagingService: a apagar token atual.');
    await _messaging.deleteToken();
    debugPrint('MessagingService: token apagado.');
  }
}
