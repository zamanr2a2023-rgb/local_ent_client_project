import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/data/firebase/admin_user_auth_service.dart';
import '../../../../core/data/firebase/firebase_storage_service.dart';
import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/media/image_compression_service.dart';
import '../../../../core/data/media/media_file_extension.dart';
import '../../domain/entities/admin_user.dart';
import '../../domain/entities/admin_user_draft.dart';
import '../../domain/entities/admin_user_update.dart';
import '../../domain/exceptions/admin_user_exceptions.dart';
import '../../domain/repositories/admin_users_repository.dart';
import '../mappers/admin_user_firestore_mapper.dart';

class AdminUsersRepositoryImpl implements AdminUsersRepository {
  AdminUsersRepositoryImpl(
    this._authService,
    this._firestoreService,
    this._storageService,
    this._compressionService,
    this._mapper,
  );

  final AdminUserAuthService _authService;
  final FirestoreService _firestoreService;
  final FirebaseStorageService _storageService;
  final ImageCompressionService _compressionService;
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
    try {
      final credential = await _authService.createUser(
        email: draft.email,
        password: draft.password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AdminUserCreationFailedException(
          'Credenciais sem utilizador.',
        );
      }
      await _firestoreService.setDocument<Map<String, dynamic>>(
        path: 'users/${user.uid}',
        value: _mapper.toCreateJson(draft),
        toFirestore: (value) => value,
      );
      developer.log(
        'Utilizador ${user.uid} guardado no Firestore.',
        name: 'AdminUsersRepositoryImpl',
      );
    } on FirebaseAuthException catch (error, stackTrace) {
      developer.log(
        'Falha ao criar utilizador na autenticação.',
        name: 'AdminUsersRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      throw _mapAuthException(error, draft.email);
    } on FirebaseException catch (error, stackTrace) {
      developer.log(
        'Falha ao guardar utilizador no Firestore.',
        name: 'AdminUsersRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      throw const AdminUserCreationFailedException();
    } catch (error, stackTrace) {
      developer.log(
        'Falha inesperada ao criar utilizador.',
        name: 'AdminUsersRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      throw const AdminUserCreationFailedException();
    }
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

  @override
  Future<String> uploadUserPhoto({
    required String userId,
    required Uint8List bytes,
    required String contentType,
  }) async {
    developer.log(
      'A enviar foto do utilizador $userId.',
      name: 'AdminUsersRepositoryImpl',
    );
    final compressed = await _compressionService.compress(
      bytes: bytes,
      contentType: contentType,
    );
    final extension = mediaFileExtension(compressed.contentType);
    final path = 'users/$userId/profile.$extension';
    return _storageService.uploadBytes(
      path: path,
      bytes: compressed.bytes,
      contentType: compressed.contentType,
    );
  }

  AdminUserCreationException _mapAuthException(
    FirebaseAuthException error,
    String email,
  ) {
    switch (error.code) {
      case 'email-already-in-use':
        return AdminUserEmailInUseException(email);
      case 'invalid-email':
        return AdminUserInvalidEmailException(email);
      case 'weak-password':
        return AdminUserWeakPasswordException(
          error.message ?? 'Palavra-passe fraca.',
        );
      case 'operation-not-allowed':
        return const AdminUserOperationNotAllowedException();
      default:
        return AdminUserCreationFailedException(
          error.message ?? 'Falha desconhecida na autenticação.',
        );
    }
  }
}
