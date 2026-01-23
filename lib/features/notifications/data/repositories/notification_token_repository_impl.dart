import 'dart:developer' as developer;

import '../../domain/repositories/notification_token_repository.dart';
import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/realtime_db_service.dart';

class NotificationTokenRepositoryImpl implements NotificationTokenRepository {
  NotificationTokenRepositoryImpl(this._firestoreService, this._realtimeDb);

  final FirestoreService _firestoreService;
  final RealtimeDbService _realtimeDb;

  @override
  Future<void> registerToken(String token) async {
    developer.log(
      'A registar token de notificações.',
      name: 'NotificationTokenRepositoryImpl',
    );
    await Future.wait([
      _storeTokenInFirestore(token),
      _storeTokenInRealtimeDb(token),
    ]);
  }

  Future<void> _storeTokenInFirestore(String token) async {
    const path = 'notification_tokens/latest';
    await _firestoreService.setDocument<Map<String, dynamic>>(
      path: path,
      value: <String, dynamic>{
        'token': token,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      },
      toFirestore: (value) => value,
    );
  }

  Future<void> _storeTokenInRealtimeDb(String token) async {
    await _realtimeDb.setValue(
      path: '/notification_tokens/latest',
      value: <String, dynamic>{
        'token': token,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      },
    );
  }
}
