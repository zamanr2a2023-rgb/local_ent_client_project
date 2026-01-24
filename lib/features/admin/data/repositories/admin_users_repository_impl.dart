import 'dart:developer' as developer;

import '../../../../core/data/firebase/admin_user_auth_service.dart';
import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/admin_user.dart';
import '../../domain/entities/admin_user_draft.dart';
import '../../domain/entities/admin_user_update.dart';
import '../../domain/repositories/admin_users_repository.dart';
import '../mappers/admin_user_firestore_mapper.dart';

class AdminUsersRepositoryImpl implements AdminUsersRepository {
  AdminUsersRepositoryImpl(
    this._authService,
    this._firestoreService,
    this._mapper,
  );

  final AdminUserAuthService _authService;
  final FirestoreService _firestoreService;
  final AdminUserFirestoreMapper _mapper;

  @override
  Stream<List<AdminUser>> watchUsers() {
    developer.log('A observar utilizadores.', name: 'AdminUsersRepositoryImpl');
    return _firestoreService.streamCollection(
      path: 'users',
      queryBuilder: (collection) => collection,
      fromFirestore: _mapper.fromJson,
    );
  }

  @override
  Future<void> createUser(AdminUserDraft draft) async {
    developer.log(
      'A criar utilizador ${draft.email}.',
      name: 'AdminUsersRepositoryImpl',
    );
    final credential = await _authService.createUser(
      email: draft.email,
      password: draft.password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('Credenciais sem utilizador.');
    }
    await _firestoreService.setDocument<Map<String, dynamic>>(
      path: 'users/${user.uid}',
      value: _mapper.toCreateJson(draft),
      toFirestore: (value) => value,
    );
  }

  @override
  Future<void> updateUser(AdminUserUpdate update) async {
    developer.log(
      'A atualizar utilizador ${update.id}.',
      name: 'AdminUsersRepositoryImpl',
    );
    await _firestoreService.updateDocument(
      path: 'users/${update.id}',
      data: _mapper.toUpdateJson(update),
    );
  }
}
