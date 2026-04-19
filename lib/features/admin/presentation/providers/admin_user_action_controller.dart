import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/admin_user_draft.dart';
import '../../domain/entities/admin_user_update.dart';
import '../../domain/exceptions/admin_user_exceptions.dart';
import '../../application/providers/admin_users_domain_providers.dart';
import '../../domain/usecases/create_admin_user.dart';
import '../../domain/usecases/update_admin_user.dart';
import '../../domain/usecases/upload_admin_user_photo.dart';
import '../../domain/repositories/admin_users_repository.dart';
import 'admin_user_action_state.dart';

final adminUserActionControllerProvider =
    StateNotifierProvider<AdminUserActionController, AdminUserActionState>(
      (ref) {
        return AdminUserActionController(
          ref.watch(createAdminUserProvider),
          ref.watch(updateAdminUserProvider),
          ref.watch(uploadAdminUserPhotoProvider),
          ref.watch(adminUsersRepositoryProvider),
        );
      },
    );

class AdminUserActionController extends StateNotifier<AdminUserActionState> {
  AdminUserActionController(
    this._createAdminUser,
    this._updateAdminUser,
    this._uploadAdminUserPhoto,
    this._adminUsersRepository,
  ) : super(const AdminUserActionState.idle());

  final CreateAdminUser _createAdminUser;
  final UpdateAdminUser _updateAdminUser;
  final UploadAdminUserPhoto _uploadAdminUserPhoto;
  final AdminUsersRepository _adminUsersRepository;

  Future<bool> createUser(
    AdminUserDraft draft, {
    required Uint8List? photoBytes,
    required String? photoContentType,
  }) async {
    developer.log(
      'Pedido para criar utilizador.',
      name: 'AdminUserActionController',
    );

    if (draft.name.trim().isEmpty ||
        draft.email.trim().isEmpty ||
        draft.password.trim().isEmpty) {
      developer.log(
        'Campos obrigatórios em falta ao criar utilizador.',
        name: 'AdminUserActionController',
      );
      state = state.copyWith(
        status: AdminUserActionStatus.error,
        error: AdminUserActionError.missingFields,
        action: AdminUserActionType.create,
      );
      return false;
    }

    state = state.copyWith(
      status: AdminUserActionStatus.loading,
      error: null,
      action: AdminUserActionType.create,
    );

    try {
      final userId = await _createAdminUser(draft);
      final photoUrl = await _uploadPhotoIfNeeded(
        userId: userId,
        photoBytes: photoBytes,
        photoContentType: photoContentType,
      );
      if (photoUrl != null) {
        await _updateAdminUser(
          AdminUserUpdate(
            id: userId,
            name: draft.name,
            phone: draft.phone,
            email: draft.email,
            role: draft.role,
            isActive: draft.isActive,
            driverAvailability: draft.driverAvailability,
            photoUrl: photoUrl,
          ),
        );
      }
      developer.log(
        'Utilizador criado com sucesso.',
        name: 'AdminUserActionController',
      );
      state = state.copyWith(
        status: AdminUserActionStatus.success,
        error: null,
        action: AdminUserActionType.create,
      );
      return true;
    } catch (error, stackTrace) {
      final actionError = _resolveError(error);
      developer.log(
        'Erro mapeado ao criar utilizador: $actionError.',
        name: 'AdminUserActionController',
      );
      developer.log(
        'Falha ao criar utilizador.',
        name: 'AdminUserActionController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: AdminUserActionStatus.error,
        error: actionError,
        action: AdminUserActionType.create,
      );
      return false;
    }
  }

  Future<bool> updateUser(
    AdminUserUpdate update, {
    required Uint8List? photoBytes,
    required String? photoContentType,
  }) async {
    developer.log(
      'Pedido para atualizar utilizador.',
      name: 'AdminUserActionController',
    );
    state = state.copyWith(
      status: AdminUserActionStatus.loading,
      error: null,
      action: AdminUserActionType.update,
    );

    try {
      final photoUrl = await _uploadPhotoIfNeeded(
        userId: update.id,
        photoBytes: photoBytes,
        photoContentType: photoContentType,
      );
      await _updateAdminUser(
        AdminUserUpdate(
          id: update.id,
          name: update.name,
          phone: update.phone,
          email: update.email,
          role: update.role,
          isActive: update.isActive,
          driverAvailability: update.driverAvailability,
          photoUrl: photoUrl ?? update.photoUrl,
          newPassword: update.newPassword,
        ),
      );
      developer.log(
        'Utilizador atualizado com sucesso.',
        name: 'AdminUserActionController',
      );
      state = state.copyWith(
        status: AdminUserActionStatus.success,
        error: null,
        action: AdminUserActionType.update,
      );
      return true;
    } catch (error, stackTrace) {
      final actionError = _resolveError(error);
      developer.log(
        'Falha ao atualizar utilizador.',
        name: 'AdminUserActionController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: AdminUserActionStatus.error,
        error: actionError,
        action: AdminUserActionType.update,
      );
      return false;
    }
  }

  Future<bool> deleteUser(String userId) async {
    developer.log(
      'Pedido para apagar utilizador $userId.',
      name: 'AdminUserActionController',
    );
    state = state.copyWith(
      status: AdminUserActionStatus.loading,
      error: null,
      action: AdminUserActionType.delete,
    );
    try {
      await _adminUsersRepository.deleteUser(userId);
      developer.log(
        'Utilizador apagado com sucesso.',
        name: 'AdminUserActionController',
      );
      state = state.copyWith(
        status: AdminUserActionStatus.success,
        error: null,
        action: AdminUserActionType.delete,
      );
      return true;
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao apagar utilizador.',
        name: 'AdminUserActionController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: AdminUserActionStatus.error,
        error: AdminUserActionError.requestFailed,
        action: AdminUserActionType.delete,
      );
      return false;
    }
  }

  void reset() {
    if (state.status == AdminUserActionStatus.idle) {
      return;
    }
    developer.log(
      'A limpar estado de ação de utilizadores.',
      name: 'AdminUserActionController',
    );
    state = const AdminUserActionState.idle();
  }

  AdminUserActionError _resolveError(Object error) {
    if (error is AdminUserEmailInUseException) {
      return AdminUserActionError.emailInUse;
    }
    if (error is AdminUserWeakPasswordException) {
      return AdminUserActionError.weakPassword;
    }
    if (error is AdminUserInvalidEmailException) {
      return AdminUserActionError.invalidEmail;
    }
    if (error is AdminUserOperationNotAllowedException) {
      return AdminUserActionError.operationNotAllowed;
    }
    return AdminUserActionError.requestFailed;
  }

  Future<String?> _uploadPhotoIfNeeded({
    required String userId,
    required Uint8List? photoBytes,
    required String? photoContentType,
  }) async {
    if (photoBytes == null || photoContentType == null) {
      return null;
    }
    developer.log(
      'A carregar foto do utilizador $userId.',
      name: 'AdminUserActionController',
    );
    return _uploadAdminUserPhoto(
      userId: userId,
      bytes: photoBytes,
      contentType: photoContentType,
    );
  }
}
