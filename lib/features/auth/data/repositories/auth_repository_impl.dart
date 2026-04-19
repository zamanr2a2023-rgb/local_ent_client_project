import 'dart:async';
import 'dart:developer' as developer;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../../../../core/data/firebase/auth_service.dart';
import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/functions_service.dart';
import '../../../../core/data/firebase/realtime_db_auth_session_synchronizer.dart';
import '../../domain/entities/auth_status.dart';
import '../../domain/entities/manager_permission.dart';
import '../../domain/entities/manager_permissions_snapshot.dart';
import '../../domain/entities/password_help_request_result.dart';
import '../../domain/entities/profile_role.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/exceptions/auth_account_exceptions.dart';
import '../../domain/exceptions/user_profile_exceptions.dart';
import '../../domain/repositories/auth_repository.dart';
import '../mappers/user_profile_firestore_mapper.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._authService,
    this._firestoreService,
    this._functionsService,
    this._realtimeDbAuthSessionSynchronizer,
    this._profileMapper,
  );

  static const Duration _profileTimeout = Duration(seconds: 6);

  final AuthService _authService;
  final FirestoreService _firestoreService;
  final FunctionsService _functionsService;
  final RealtimeDbAuthSessionSynchronizer _realtimeDbAuthSessionSynchronizer;
  final UserProfileFirestoreMapper _profileMapper;

  @override
  Future<AuthStatus> fetchStatus() async {
    developer.log(
      'A carregar estado de autenticação.',
      name: 'AuthRepositoryImpl',
    );
    final user = _authService.currentUser();
    return _mapUserToStatus(user);
  }

  @override
  Stream<AuthStatus> watchStatus() {
    return _authService.authStateChanges().asyncMap(_mapUserToStatus);
  }

  @override
  Future<ProfileRole> fetchProfileRole() async {
    developer.log(
      'A carregar papel do perfil autenticado.',
      name: 'AuthRepositoryImpl',
    );
    final user = _authService.currentUser();
    if (user == null) {
      throw StateError('Utilizador não autenticado.');
    }
    return _resolveProfileRole(user);
  }

  @override
  String? currentUserId() {
    developer.log(
      'A obter identificador do utilizador autenticado.',
      name: 'AuthRepositoryImpl',
    );
    return _authService.currentUser()?.uid;
  }

  @override
  String? currentUserEmail() {
    developer.log(
      'A obter email do utilizador autenticado.',
      name: 'AuthRepositoryImpl',
    );
    final normalized = _authService.currentUser()?.email?.trim();
    if (normalized == null || normalized.isEmpty) {
      return null;
    }
    return normalized;
  }

  @override
  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    developer.log('A iniciar sessão com email.', name: 'AuthRepositoryImpl');
    await _authService.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _realtimeDbAuthSessionSynchronizer.synchronizeIfAuthenticated(
      reason: 'sign-in',
    );
  }

  @override
  Future<void> signOut() async {
    developer.log('A terminar sessão.', name: 'AuthRepositoryImpl');
    await _authService.signOut();
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    developer.log(
      'A iniciar alteração de palavra-passe com reautenticação.',
      name: 'AuthRepositoryImpl',
    );
    final user = _authService.currentUser();
    if (user == null) {
      throw const AuthRequiresRecentLoginException();
    }
    final supportsEmailPassword = user.providerData.any(
      (provider) => provider.providerId == 'password',
    );
    if (!supportsEmailPassword) {
      throw const AuthPasswordProviderUnsupportedException();
    }
    final email = user.email?.trim() ?? '';
    if (email.isEmpty) {
      throw const AuthPasswordProviderUnsupportedException();
    }
    try {
      await _authService.reauthenticateWithEmailPassword(
        email: email,
        password: currentPassword,
      );
      await _authService.updatePassword(newPassword: newPassword);
    } on FirebaseAuthException catch (error, stackTrace) {
      developer.log(
        'Falha ao alterar palavra-passe.',
        name: 'AuthRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      switch (error.code) {
        case 'wrong-password':
        case 'invalid-credential':
          throw const AuthWrongCurrentPasswordException();
        case 'weak-password':
          throw const AuthWeakPasswordException();
        case 'requires-recent-login':
          throw const AuthRequiresRecentLoginException();
        case 'operation-not-allowed':
        case 'user-not-found':
          throw const AuthPasswordProviderUnsupportedException();
        default:
          throw const AuthAccountException(
            'Não foi possível alterar a palavra-passe.',
          );
      }
    }
  }

  @override
  Future<ManagerPermissionsSnapshot> fetchManagerPermissions({
    bool forceRefresh = false,
  }) async {
    final user = _authService.currentUser();
    if (user == null) {
      developer.log(
        'CRITICAL: pedido de permissões sem utilizador autenticado.',
        name: 'AuthRepositoryImpl',
        level: 1000,
      );
      return ManagerPermissionsSnapshot.managerBlocked();
    }

    final role = await _resolveProfileRole(user, forceRefresh: forceRefresh);
    if (role == ProfileRole.admin) {
      return ManagerPermissionsSnapshot.allowAll();
    }
    if (role != ProfileRole.manager) {
      return ManagerPermissionsSnapshot.managerBlocked();
    }

    final tokenResult = await _authService
        .getIdTokenResult(user, forceRefresh: forceRefresh)
        .timeout(_profileTimeout);
    final rawPermissions = tokenResult.claims?['mp'];
    if (rawPermissions is! Map) {
      developer.log(
        'Permissões de manager ausentes nas claims. Manager ficará bloqueado.',
        name: 'AuthRepositoryImpl',
      );
      return ManagerPermissionsSnapshot.managerBlocked();
    }

    final normalized = <ManagerPermission, bool>{
      for (final permission in ManagerPermission.values)
        permission: rawPermissions[permission.code] == true,
    };
    return ManagerPermissionsSnapshot(
      isConfigured: true,
      grants: normalized,
    );
  }

  @override
  Future<PasswordHelpRequestResult> requestPasswordHelp({
    required String emailOrLogin,
  }) async {
    final normalizedInput = emailOrLogin.trim().toLowerCase();
    developer.log(
      'A submeter pedido operacional de ajuda para palavra-passe.',
      name: 'AuthRepositoryImpl',
    );
    try {
      final response = await _functionsService.call<Map<String, dynamic>>(
        name: 'requestPasswordHelp',
        parameters: <String, dynamic>{
          'emailOrLogin': normalizedInput,
        },
      );
      final supportPhone = _normalizeSupportPhone(response);
      return PasswordHelpRequestResult(
        ok: response?['ok'] == true || response == null,
        supportPhone: supportPhone,
      );
    } on FirebaseFunctionsException catch (error, stackTrace) {
      if (error.code == 'failed-precondition' ||
          error.code == 'unauthenticated') {
        developer.log(
          'Pedido de ajuda para palavra-passe bloqueado por App Check '
          '(code=${error.code}). Em debug, confirma o debug provider ativo '
          'e regista o debug token no Firebase Console antes de repetir.',
          name: 'AuthRepositoryImpl',
          level: 1000,
          error: error,
          stackTrace: stackTrace,
        );
        throw const AuthPasswordHelpRequestException();
      }
      developer.log(
        'Falha ao submeter pedido de ajuda para palavra-passe '
        '(code=${error.code}).',
        name: 'AuthRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      throw const AuthPasswordHelpRequestException();
    } catch (error, stackTrace) {
      developer.log(
        'Falha inesperada ao submeter pedido de ajuda para palavra-passe.',
        name: 'AuthRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      throw const AuthPasswordHelpRequestException();
    }
  }

  String? _normalizeSupportPhone(Map<String, dynamic>? response) {
    final raw = response?['supportPhone'];
    if (raw is! String) {
      return null;
    }
    final normalized = raw.trim();
    return normalized.isEmpty ? null : normalized;
  }

  Future<AuthStatus> _mapUserToStatus(User? user) async {
    if (user == null) {
      return const AuthStatus(isAvailable: false, role: ProfileRole.client);
    }

    try {
      final role = await _resolveProfileRole(user);
      return AuthStatus(isAvailable: true, role: role);
    } on UserProfileMissingException catch (error, stackTrace) {
      developer.log(
        'Perfil em falta; a negar acesso.',
        name: 'AuthRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      return const AuthStatus(isAvailable: false, role: ProfileRole.client);
    } on TimeoutException catch (error, stackTrace) {
      developer.log(
        'Timeout ao validar perfil; a negar acesso.',
        name: 'AuthRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      return const AuthStatus(isAvailable: false, role: ProfileRole.client);
    } on FirebaseException catch (error, stackTrace) {
      developer.log(
        'Falha ao validar perfil; a negar acesso.',
        name: 'AuthRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      return const AuthStatus(isAvailable: false, role: ProfileRole.client);
    }
  }

  Future<ProfileRole> _resolveProfileRole(
    User user, {
    bool forceRefresh = false,
  }) async {
    final claimedRole = await _loadRoleFromClaims(
      user,
      forceRefresh: forceRefresh,
    );
    if (claimedRole != null) {
      developer.log(
        'Papel obtido via custom claims: ${claimedRole.name}.',
        name: 'AuthRepositoryImpl',
      );
      await _ensureProfileExists(user, claimedRole);
      return claimedRole;
    }

    final profile = await _fetchUserProfile(user);
    return profile.role;
  }

  Future<ProfileRole?> _loadRoleFromClaims(
    User user, {
    bool forceRefresh = false,
  }) async {
    try {
      final tokenResult = await _authService
          .getIdTokenResult(user, forceRefresh: forceRefresh)
          .timeout(_profileTimeout);
      final roleValue = tokenResult.claims?['role'];
      if (roleValue is String && roleValue.isNotEmpty) {
        return _mapRoleValue(roleValue);
      }
    } on TimeoutException catch (error, stackTrace) {
      developer.log(
        'Timeout ao obter claims do utilizador.',
        name: 'AuthRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
    } on FirebaseException catch (error, stackTrace) {
      developer.log(
        'Falha ao obter claims do utilizador.',
        name: 'AuthRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
    }
    return null;
  }

  Future<UserProfile> _fetchUserProfile(User user) async {
    final path = _profilePath(user.uid);
    developer.log(
      'A carregar perfil do utilizador em $path.',
      name: 'AuthRepositoryImpl',
    );
    UserProfile? profile;
    try {
      profile = await _firestoreService
          .getDocument(
            path: path,
            fromFirestore: (json) =>
                _profileMapper.fromJson(json, uid: user.uid),
          )
          .timeout(_profileTimeout);
    } on TimeoutException catch (error, stackTrace) {
      developer.log(
        'Timeout ao obter perfil do utilizador.',
        name: 'AuthRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    } on FirebaseException catch (error, stackTrace) {
      developer.log(
        'Falha ao obter perfil do utilizador.',
        name: 'AuthRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
    if (profile == null) {
      developer.log(
        'Perfil em falta para ${user.uid}.',
        name: 'AuthRepositoryImpl',
      );
      throw UserProfileMissingException(user.uid);
    }
    return profile;
  }

  Future<void> _ensureProfileExists(User user, ProfileRole role) async {
    final path = _profilePath(user.uid);
    developer.log(
      'A validar existência do perfil em $path.',
      name: 'AuthRepositoryImpl',
    );
    UserProfile? profile;
    try {
      profile = await _firestoreService
          .getDocument(
            path: path,
            fromFirestore: (json) =>
                _profileMapper.fromJson(json, uid: user.uid),
          )
          .timeout(_profileTimeout);
    } on TimeoutException catch (error, stackTrace) {
      developer.log(
        'Timeout ao validar perfil do utilizador.',
        name: 'AuthRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    } on FirebaseException catch (error, stackTrace) {
      developer.log(
        'Falha ao validar perfil do utilizador.',
        name: 'AuthRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
    if (profile != null) {
      return;
    }
    developer.log(
      'Perfil não encontrado para ${user.uid}.',
      name: 'AuthRepositoryImpl',
    );
    throw UserProfileMissingException(user.uid);
  }

  ProfileRole _mapRoleValue(String value) {
    switch (value) {
      case 'client':
        return ProfileRole.client;
      case 'driver':
        return ProfileRole.driver;
      case 'manager':
        return ProfileRole.manager;
      case 'admin':
        return ProfileRole.admin;
    }
    throw UserProfileRoleUnsupportedException(value);
  }

  String _profilePath(String uid) {
    return 'users/$uid';
  }
}
