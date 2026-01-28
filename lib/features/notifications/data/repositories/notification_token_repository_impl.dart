import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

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
    developer.log(
      'A registar token de notificações para $userId.',
      name: 'NotificationTokenRepositoryImpl',
    );
    await _firestoreService.setDocument<Map<String, dynamic>>(
      path: 'users/$userId',
      value: <String, dynamic>{
        'fcmToken': token,
        'fcmTokens': FieldValue.arrayUnion([token]),
        'notificationTokens': FieldValue.arrayUnion([token]),
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      },
      toFirestore: (value) => value,
      options: const SetOptions(merge: true),
    );
  }
}
