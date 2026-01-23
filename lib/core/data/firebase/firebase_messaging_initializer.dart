import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../../../features/notifications/domain/usecases/register_notification_token.dart';
import 'messaging_service.dart';

class FirebaseMessagingInitializer {
  FirebaseMessagingInitializer(
    this._messagingService,
    this._registerNotificationToken,
  );

  final MessagingService _messagingService;
  final RegisterNotificationToken _registerNotificationToken;
  StreamSubscription<String>? _tokenSubscription;

  Future<void> initialize() async {
    developer.log(
      'A iniciar configuração de notificações.',
      name: 'FirebaseMessagingInitializer',
    );
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      developer.log(
        'A solicitar permissões de notificações (iOS).',
        name: 'FirebaseMessagingInitializer',
      );
      await _messagingService.requestPermission();
    } else {
      developer.log(
        'Permissões iOS não aplicáveis nesta plataforma.',
        name: 'FirebaseMessagingInitializer',
      );
    }

    final token = await _messagingService.getToken();
    if (token == null) {
      developer.log(
        'Token de notificações indisponível.',
        name: 'FirebaseMessagingInitializer',
      );
    } else {
      developer.log(
        'Token de notificações obtido, a registar.',
        name: 'FirebaseMessagingInitializer',
      );
      await _registerNotificationToken(token);
    }

    _tokenSubscription ??= _messagingService.onTokenRefresh.listen((
      token,
    ) async {
      developer.log(
        'Token de notificações renovado, a registar.',
        name: 'FirebaseMessagingInitializer',
      );
      await _registerNotificationToken(token);
    });
  }
}
