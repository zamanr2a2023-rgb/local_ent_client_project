import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../../../features/auth/domain/entities/auth_status.dart';
import '../../../features/auth/domain/usecases/get_current_user_id.dart';
import '../../../features/auth/domain/usecases/watch_auth_status.dart';
import '../../../features/notifications/domain/usecases/register_notification_token.dart';
import 'messaging_service.dart';

class FirebaseMessagingInitializer {
  FirebaseMessagingInitializer(
    this._messagingService,
    this._registerNotificationToken,
    this._getCurrentUserId,
    this._watchAuthStatus,
  );

  final MessagingService _messagingService;
  final RegisterNotificationToken _registerNotificationToken;
  final GetCurrentUserId _getCurrentUserId;
  final WatchAuthStatus _watchAuthStatus;
  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<AuthStatus>? _authSubscription;
  String? _currentToken;
  String? _lastRegisteredUserId;
  String? _lastRegisteredToken;

  Future<void> initialize() async {
    developer.log(
      'A iniciar configuração de notificações.',
      name: 'FirebaseMessagingInitializer',
    );
    final needsRuntimePermission =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android;
    if (needsRuntimePermission) {
      developer.log(
        'A solicitar permissões de notificações.',
        name: 'FirebaseMessagingInitializer',
      );
      await _messagingService.requestPermission();
    } else {
      developer.log(
        'Permissões de notificações não aplicáveis nesta plataforma.',
        name: 'FirebaseMessagingInitializer',
      );
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await _messagingService.setForegroundPresentationOptions();
    }

    _currentToken = await _messagingService.getToken();
    if (_currentToken == null) {
      developer.log(
        'Token de notificações indisponível.',
        name: 'FirebaseMessagingInitializer',
      );
    } else {
      developer.log(
        'Token de notificações obtido, a registar.',
        name: 'FirebaseMessagingInitializer',
      );
      await _registerTokenForCurrentUser(_currentToken!);
    }

    _tokenSubscription ??= _messagingService.onTokenRefresh.listen((token) {
      unawaited(_handleTokenRefresh(token));
    });

    _authSubscription ??= _watchAuthStatus().listen((_) {
      unawaited(_handleAuthStatusChanged());
    });
  }

  Future<void> _registerTokenForCurrentUser(String token) async {
    final userId = _getCurrentUserId();
    if (userId == null || userId.isEmpty) {
      developer.log(
        'Token disponível, mas utilizador não autenticado.',
        name: 'FirebaseMessagingInitializer',
      );
      return;
    }
    if (_lastRegisteredUserId == userId && _lastRegisteredToken == token) {
      developer.log(
        'Token já registado nesta sessão para $userId. Sem nova escrita.',
        name: 'FirebaseMessagingInitializer',
      );
      return;
    }
    developer.log(
      'A registar token atual para $userId.',
      name: 'FirebaseMessagingInitializer',
    );
    await _registerNotificationToken(token: token, userId: userId);
    _lastRegisteredUserId = userId;
    _lastRegisteredToken = token;
    developer.log(
      'Token registado com sucesso para $userId.',
      name: 'FirebaseMessagingInitializer',
    );
  }

  Future<void> _handleTokenRefresh(String token) async {
    developer.log(
      'Token de notificações renovado, a registar.',
      name: 'FirebaseMessagingInitializer',
    );
    _currentToken = token;
    try {
      await _registerTokenForCurrentUser(token);
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao registar token renovado.',
        name: 'FirebaseMessagingInitializer',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _handleAuthStatusChanged() async {
    final userId = _getCurrentUserId();
    developer.log(
      'Mudança de autenticação observada. uid=${userId ?? "null"}.',
      name: 'FirebaseMessagingInitializer',
    );
    if (userId == null || userId.isEmpty) {
      _currentToken = null;
      _lastRegisteredUserId = null;
      _lastRegisteredToken = null;
      return;
    }
    _currentToken ??= await _messagingService.getToken();
    if (_currentToken == null) {
      developer.log(
        'Sem token FCM disponível após autenticação.',
        name: 'FirebaseMessagingInitializer',
      );
      return;
    }
    try {
      await _registerTokenForCurrentUser(_currentToken!);
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao registar token após autenticação.',
        name: 'FirebaseMessagingInitializer',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void dispose() {
    _tokenSubscription?.cancel();
    _tokenSubscription = null;
    _authSubscription?.cancel();
    _authSubscription = null;
  }
}
