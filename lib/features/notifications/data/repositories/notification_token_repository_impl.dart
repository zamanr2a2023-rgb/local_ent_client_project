import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../domain/repositories/notification_token_repository.dart';
import '../../../../core/data/firebase/firestore_service.dart';

class NotificationTokenRepositoryImpl implements NotificationTokenRepository {
  NotificationTokenRepositoryImpl(this._firestoreService);

  final FirestoreService _firestoreService;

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
        if (appVersion.isNotEmpty) 'appVersion': appVersion,
      },
      toFirestore: (value) => value,
      options: SetOptions(merge: true),
    );
  }

  String _resolvePlatform() {
    if (kIsWeb) {
      return 'web';
    }
    return defaultTargetPlatform.name;
  }
}
