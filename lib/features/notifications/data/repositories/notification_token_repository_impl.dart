import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../domain/repositories/notification_token_repository.dart';
import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/messaging_service.dart';

class NotificationTokenRepositoryImpl implements NotificationTokenRepository {
  NotificationTokenRepositoryImpl(
    this._firestoreService,
    this._messagingService,
  );

  static const int _tokenTtlDays = 60;

  final FirestoreService _firestoreService;
  final MessagingService _messagingService;

  @override
  Future<void> registerToken({
    required String token,
    required String userId,
  }) async {
    const appVersion = String.fromEnvironment('APP_VERSION');
    final platform = _resolvePlatform();
    final tokenPath = 'users/$userId/fcmTokens/$token';
    developer.log(
      'A registar token de notificações para $userId em $tokenPath.',
      name: 'NotificationTokenRepositoryImpl',
    );
    await _firestoreService.setDocument<Map<String, dynamic>>(
      path: tokenPath,
      value: <String, dynamic>{
        'token': token,
        'platform': platform,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'lastSeenAt': FieldValue.serverTimestamp(),
        'enabled': true,
        'tokenExpiresAt': Timestamp.fromDate(
          DateTime.now().add(const Duration(days: _tokenTtlDays)),
        ),
        if (appVersion.isNotEmpty) 'appVersion': appVersion,
      },
      toFirestore: (value) => value,
      options: SetOptions(merge: true),
    );
  }

  @override
  Future<void> removeCurrentToken({required String userId}) async {
    developer.log(
      'A iniciar remoção do token atual para $userId.',
      name: 'NotificationTokenRepositoryImpl',
    );
    final token = await _messagingService.getToken();
    if (token == null) {
      developer.log(
        'Token indisponível para remoção.',
        name: 'NotificationTokenRepositoryImpl',
      );
      return;
    }

    final tokenPath = 'users/$userId/fcmTokens/$token';
    developer.log(
      'A desativar token em $tokenPath.',
      name: 'NotificationTokenRepositoryImpl',
    );
    try {
      await _firestoreService.updateDocument(
        path: tokenPath,
        data: <String, dynamic>{
          'enabled': false,
          'updatedAt': FieldValue.serverTimestamp(),
          'tokenExpiresAt': Timestamp.fromDate(
            DateTime.now().add(const Duration(days: _tokenTtlDays)),
          ),
        },
      );
      developer.log(
        'Token desativado em Firestore.',
        name: 'NotificationTokenRepositoryImpl',
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao desativar token em Firestore.',
        name: 'NotificationTokenRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
    }

    try {
      await _messagingService.deleteToken();
      developer.log(
        'Token removido no MessagingService.',
        name: 'NotificationTokenRepositoryImpl',
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao remover token no MessagingService.',
        name: 'NotificationTokenRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  String _resolvePlatform() {
    if (kIsWeb) {
      return 'web';
    }
    return defaultTargetPlatform.name;
  }
}
