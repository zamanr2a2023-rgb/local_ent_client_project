import 'dart:developer';

import '../../domain/repositories/session_repository.dart';
import '../../../profiles/domain/entities/user_profile.dart';
import '../../../shared/data/mock_data_store.dart';

class MockAuthRepository implements SessionRepository {
  MockAuthRepository(this._store);

  final MockDataStore _store;

  @override
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    log('Mock sign-in attempt for email=$email.',
        name: 'MockAuthRepository');
    final normalizedEmail = email.trim().toLowerCase();
    final expectedPassword = _store.findPasswordForEmail(normalizedEmail);
    if (expectedPassword == null) {
      log(
        'No user found for email=$normalizedEmail.',
        name: 'MockAuthRepository',
      );
      throw StateError('User not found.');
    }
    if (expectedPassword != password) {
      log(
        'Invalid password for email=$normalizedEmail.',
        name: 'MockAuthRepository',
      );
      throw StateError('Invalid credentials.');
    }
    final profile = _store.findUserByEmail(normalizedEmail);
    if (profile == null) {
      log(
        'User profile missing for email=$normalizedEmail.',
        name: 'MockAuthRepository',
      );
      throw StateError('User profile missing.');
    }
    _store.setSession(profile);
    log(
      'Mock sign-in succeeded for userId=${profile.id}.',
      name: 'MockAuthRepository',
    );
    return profile;
  }

  @override
  Future<void> signOut() async {
    final currentUserId = _store.currentSession?.id;
    log(
      'Mock sign-out requested for userId=$currentUserId.',
      name: 'MockAuthRepository',
    );
    _store.setSession(null);
    log('Mock sign-out completed.', name: 'MockAuthRepository');
  }

  @override
  Stream<UserProfile?> watchSession() {
    log('Mock session stream started.', name: 'MockAuthRepository');
    return _store.watchSession();
  }
}
