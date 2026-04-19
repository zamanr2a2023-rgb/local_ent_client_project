import 'dart:async';
import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/data/firebase/admin_user_auth_service.dart';
import '../../../../core/data/firebase/firebase_storage_service.dart';
import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/functions_service.dart';
import '../../../../core/data/firebase/validation/firestore_write_action.dart';
import '../../../../core/data/media/image_compression_service.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/data/media/media_file_extension.dart';
import '../../../auth/domain/entities/profile_role.dart';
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
    this._functionsService,
    this._storageService,
    this._compressionService,
    this._mapper,
  );

  static const int _defaultDebtLimitMinor = -2000;

  final AdminUserAuthService _authService;
  final FirestoreService _firestoreService;
  final FunctionsService _functionsService;
  final FirebaseStorageService _storageService;
  final ImageCompressionService _compressionService;
  final AdminUserFirestoreMapper _mapper;

  @override
  Stream<List<AdminUser>> watchUsers() {
    developer.log('A observar utilizadores.', name: 'AdminUsersRepositoryImpl');
    final usersStream = _firestoreService.streamCollection(
      path: 'users',
      queryBuilder: (collection) => collection,
      fromFirestore: _mapper.fromJson,
    );
    final driverStatusStream = _firestoreService.streamCollection(
      path: 'driverStatus',
      queryBuilder: (collection) => collection,
      fromFirestore: _mapDriverAvailability,
    );
    return _combineUsersAndDriverStatus(usersStream, driverStatusStream);
  }

  @override
  Stream<List<AdminUser>> watchDriverUsers() {
    developer.log(
      'A observar apenas motoristas.',
      name: 'AdminUsersRepositoryImpl',
    );
    final usersStream = _firestoreService.streamCollection(
      path: 'users',
      queryBuilder: (collection) =>
          collection.where('role', isEqualTo: 'driver'),
      fromFirestore: _mapper.fromJson,
    );
    final driverStatusStream = _firestoreService.streamCollection(
      path: 'driverStatus',
      queryBuilder: (collection) => collection,
      fromFirestore: _mapDriverAvailability,
    );
    return _combineUsersAndDriverStatus(usersStream, driverStatusStream);
  }

  @override
  Stream<List<AdminUser>> watchClientUsers() {
    developer.log(
      'A observar apenas clientes.',
      name: 'AdminUsersRepositoryImpl',
    );
    return _firestoreService.streamCollection(
      path: 'users',
      queryBuilder: (collection) =>
          collection.where('role', isEqualTo: 'client'),
      fromFirestore: _mapper.fromJson,
    );
  }

  @override
  Future<String> createUser(AdminUserDraft draft) async {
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
      await _firestoreService.runBatch((batch) async {
        final userRef = _firestoreService.document('users/${user.uid}');
        final userPayload = _mapper.toCreateJson(draft);
        _firestoreService.validateWrite(
          path: 'users/${user.uid}',
          data: userPayload,
          action: FirestoreWriteAction.create,
        );
        batch.set(userRef, userPayload);
        if (draft.role == ProfileRole.client) {
          final balanceRef = _firestoreService.document('balances/${user.uid}');
          final balancePayload = {
            'balance': const Money(
              amountMinor: 0,
              currency: CurrencyCode.eur,
            ).toJson(),
            'debtLimit': Money(
              amountMinor: _defaultDebtLimitMinor,
              currency: CurrencyCode.eur,
            ).toJson(),
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          };
          _firestoreService.validateWrite(
            path: 'balances/${user.uid}',
            data: balancePayload,
            action: FirestoreWriteAction.create,
          );
          batch.set(balanceRef, balancePayload);
        }
        if (draft.role == ProfileRole.driver) {
          final statusRef = _firestoreService.document(
            'driverStatus/${user.uid}',
          );
          final statusPayload = {
            'isAvailable': false,
            'isActive': draft.isActive,
            'availabilityEnabled': draft.driverAvailability,
            'updatedAt': FieldValue.serverTimestamp(),
          };
          _firestoreService.validateWrite(
            path: 'driverStatus/${user.uid}',
            data: statusPayload,
            action: FirestoreWriteAction.create,
          );
          batch.set(statusRef, statusPayload);
        }
      });
      developer.log(
        'Utilizador ${user.uid} guardado no Firestore.',
        name: 'AdminUsersRepositoryImpl',
      );
      return user.uid;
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
    final newPassword = update.newPassword?.trim() ?? '';
    if (newPassword.isNotEmpty) {
      try {
        await _functionsService.call<void>(
          name: 'adminUpdateUserPassword',
          parameters: <String, dynamic>{
            'userId': update.id,
            'newPassword': newPassword,
          },
        );
      } on FirebaseFunctionsException catch (error, stackTrace) {
        developer.log(
          'Falha ao atualizar password do utilizador ${update.id}.',
          name: 'AdminUsersRepositoryImpl',
          error: error,
          stackTrace: stackTrace,
        );
        if (error.code == 'invalid-argument') {
          throw const AdminUserWeakPasswordException(
            'A palavra-passe deve ter pelo menos 6 caracteres.',
          );
        }
        throw const AdminUserCreationFailedException(
          'Falha ao atualizar a palavra-passe do utilizador.',
        );
      }
    }
    await _firestoreService.updateDocument(
      path: 'users/${update.id}',
      data: _mapper.toUpdateJson(update),
    );
    await _syncDriverAvailability(update);
  }

  @override
  Future<void> deleteUser(String userId) async {
    developer.log(
      'A pedir remoção do utilizador $userId.',
      name: 'AdminUsersRepositoryImpl',
    );
    await _functionsService.call<void>(
      name: 'adminDeleteUser',
      parameters: {'userId': userId},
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

  Stream<List<AdminUser>> _combineUsersAndDriverStatus(
    Stream<List<AdminUser>> usersStream,
    Stream<List<_DriverAvailabilitySnapshot>> statusStream,
  ) {
    final controller = StreamController<List<AdminUser>>();
    List<AdminUser> users = <AdminUser>[];
    Map<String, _DriverAvailabilitySnapshot> statuses =
        <String, _DriverAvailabilitySnapshot>{};
    late StreamSubscription<List<AdminUser>> usersSubscription;
    late StreamSubscription<List<_DriverAvailabilitySnapshot>>
    statusSubscription;

    void forwardError(
      Object error,
      StackTrace stackTrace, {
      required String source,
    }) {
      developer.log(
        'CRITICAL: erro no stream combinado de utilizadores (fonte=$source): '
        '$error',
        name: 'AdminUsersRepositoryImpl',
        stackTrace: stackTrace,
        level: 1000,
      );
      if (!controller.isClosed) {
        controller.addError(error, stackTrace);
      }
    }

    void emit() {
      final merged = users.map((user) {
        final status = statuses[user.id];
        return AdminUser(
          id: user.id,
          name: user.name,
          phone: user.phone,
          role: user.role,
          isActive: user.isActive,
          email: user.email,
          photoUrl: user.photoUrl,
          driverAvailability: user.role == ProfileRole.driver
              ? status?.availabilityEnabled
              : null,
          passwordHelpNote: user.passwordHelpNote,
          createdAt: user.createdAt,
          updatedAt: user.updatedAt,
        );
      }).toList();
      controller.add(merged);
    }

    controller.onListen = () {
      usersSubscription = usersStream.listen(
        (event) {
          users = event;
          emit();
        },
        onError: (Object error, StackTrace stackTrace) {
          forwardError(error, stackTrace, source: 'users');
        },
      );
      statusSubscription = statusStream.listen(
        (event) {
          statuses = {
            for (final snapshot in event) snapshot.driverId: snapshot,
          };
          emit();
        },
        onError: (Object error, StackTrace stackTrace) {
          forwardError(error, stackTrace, source: 'driverStatus');
        },
      );
    };

    controller.onCancel = () async {
      await usersSubscription.cancel();
      await statusSubscription.cancel();
      await controller.close();
    };

    return controller.stream;
  }

  _DriverAvailabilitySnapshot _mapDriverAvailability(
    Map<String, dynamic> json,
    String id,
  ) {
    return _DriverAvailabilitySnapshot(
      driverId: id,
      availabilityEnabled: json['availabilityEnabled'] as bool,
    );
  }

  Future<void> _syncDriverAvailability(AdminUserUpdate update) async {
    final isDriver = update.role == ProfileRole.driver;
    final availability = update.driverAvailability;
    if (!isDriver) {
      await _firestoreService.setDocument<Map<String, dynamic>>(
        path: 'driverStatus/${update.id}',
        value: <String, dynamic>{
          'isActive': false,
          'availabilityEnabled': false,
          'isAvailable': false,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        toFirestore: (value) => value,
        options: SetOptions(merge: true),
      );
      return;
    }
    if (availability == null) {
      return;
    }
    final statusPayload = <String, dynamic>{
      'isActive': update.isActive,
      'availabilityEnabled': availability,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (!availability) {
      statusPayload['isAvailable'] = false;
    }
    await _firestoreService.setDocument<Map<String, dynamic>>(
      path: 'driverStatus/${update.id}',
      value: statusPayload,
      toFirestore: (value) => value,
      options: SetOptions(merge: true),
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

class _DriverAvailabilitySnapshot {
  const _DriverAvailabilitySnapshot({
    required this.driverId,
    required this.availabilityEnabled,
  });

  final String driverId;
  final bool availabilityEnabled;
}
