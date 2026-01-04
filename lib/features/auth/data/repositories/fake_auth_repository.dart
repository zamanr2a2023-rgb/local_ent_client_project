import 'dart:developer';

import '../../domain/entities/user_account.dart';
import '../../domain/repositories/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  UserAccount? _currentUser;

  @override
  Future<UserAccount> signIn({
    required String email,
    required String password,
  }) async {
    log('Fake sign-in attempt for email=$email.', name: 'FakeAuthRepository');
    final normalizedEmail = email.trim().toLowerCase();
    if (!normalizedEmail.contains('@')) {
      log(
        'Invalid email format provided: $email.',
        name: 'FakeAuthRepository',
      );
      throw FormatException('Invalid email address.', email);
    }

    final role = _roleFromEmail(normalizedEmail);
    if (role == null) {
      log(
        'Unsupported email role for $email.',
        name: 'FakeAuthRepository',
      );
      throw StateError('Unsupported user role for email $email.');
    }

    final account = UserAccount(
      id: normalizedEmail,
      name: _nameFromEmail(normalizedEmail),
      role: role,
    );

    _currentUser = account;
    log(
      'Fake sign-in succeeded for userId=${account.id}, role=${role.name}.',
      name: 'FakeAuthRepository',
    );
    return account;
  }

  @override
  Future<void> signOut() async {
    final userId = _currentUser?.id;
    log(
      'Fake sign-out requested for userId=$userId.',
      name: 'FakeAuthRepository',
    );
    _currentUser = null;
    log('Fake sign-out completed.', name: 'FakeAuthRepository');
  }

  @override
  UserAccount? getCurrentUser() {
    return _currentUser;
  }

  UserRole? _roleFromEmail(String email) {
    if (email.startsWith('client@')) {
      return UserRole.client;
    }
    if (email.startsWith('cliente')) {
      return UserRole.client;
    }
    if (email.startsWith('driver@')) {
      return UserRole.driver;
    }
    if (email.startsWith('motorista')) {
      return UserRole.driver;
    }
    if (email.startsWith('admin@')) {
      return UserRole.admin;
    }
    if (email.startsWith('admin')) {
      return UserRole.admin;
    }
    return null;
  }

  String _nameFromEmail(String email) {
    final localPart = email.split('@').first;
    if (localPart.isEmpty) {
      return 'User';
    }
    return localPart[0].toUpperCase() + localPart.substring(1);
  }
}
