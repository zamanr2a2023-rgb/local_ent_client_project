import 'dart:async';
import 'dart:developer' as developer;

import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/data/firebase/auth_service.dart';
import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/auth_status.dart';
import '../../domain/entities/profile_role.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/exceptions/user_profile_exceptions.dart';
import '../../domain/repositories/auth_repository.dart';
import '../mappers/user_profile_firestore_mapper.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._authService,
    this._firestoreService,
    this._profileMapper,
  );

  static const Duration _profileTimeout = Duration(seconds: 6);

  final AuthService _authService;
  final FirestoreService _firestoreService;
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
  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    developer.log(
      'A iniciar sessão com email.',
      name: 'AuthRepositoryImpl',
    );
    await _authService.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> signOut() async {
    developer.log(
      'A terminar sessão.',
      name: 'AuthRepositoryImpl',
    );
    await _authService.signOut();
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    developer.log(
      'A enviar email de recuperação.',
      name: 'AuthRepositoryImpl',
    );
    await _authService.sendPasswordResetEmail(email: email);
  }

  Future<AuthStatus> _mapUserToStatus(User? user) async {
    if (user == null) {
      return const AuthStatus(
        isAvailable: false,
        role: ProfileRole.client,
      );
    }

    final role = await _resolveProfileRole(user);
    return AuthStatus(
      isAvailable: true,
      role: role,
    );
  }

  Future<ProfileRole> _resolveProfileRole(User user) async {
    final claimedRole = await _loadRoleFromClaims(user);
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

  Future<ProfileRole?> _loadRoleFromClaims(User user) async {
    try {
      final tokenResult = await _authService
          .getIdTokenResult(user)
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
      profile = await _firestoreService.getDocument(
        path: path,
        fromFirestore: (json) => _profileMapper.fromJson(json, uid: user.uid),
      ).timeout(_profileTimeout);
    } on TimeoutException catch (error, stackTrace) {
      developer.log(
        'Timeout ao obter perfil do utilizador, a usar perfil base.',
        name: 'AuthRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      developer.log(
        'A manter perfil base apenas localmente para evitar sobrescrever dados.',
        name: 'AuthRepositoryImpl',
      );
      return _buildDefaultProfile(user, ProfileRole.client);
    } on FirebaseException catch (error, stackTrace) {
      developer.log(
        'Falha ao obter perfil do utilizador, a usar perfil base.',
        name: 'AuthRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      developer.log(
        'A manter perfil base apenas localmente para evitar sobrescrever dados.',
        name: 'AuthRepositoryImpl',
      );
      return _buildDefaultProfile(user, ProfileRole.client);
    }
    if (profile == null) {
      developer.log(
        'Perfil em falta para ${user.uid}. A criar perfil base.',
        name: 'AuthRepositoryImpl',
      );
      final createdProfile = _buildDefaultProfile(user, ProfileRole.client);
      try {
        await _firestoreService.setDocument(
          path: path,
          value: createdProfile,
          toFirestore: _profileMapper.toCreateJson,
        ).timeout(_profileTimeout);
      } on TimeoutException catch (error, stackTrace) {
        developer.log(
          'Timeout ao gravar perfil base. O acesso continua em modo local.',
          name: 'AuthRepositoryImpl',
          error: error,
          stackTrace: stackTrace,
        );
      } on FirebaseException catch (error, stackTrace) {
        developer.log(
          'Falha ao gravar perfil base. O acesso continua em modo local.',
          name: 'AuthRepositoryImpl',
          error: error,
          stackTrace: stackTrace,
        );
      }
      return createdProfile;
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
      profile = await _firestoreService.getDocument(
        path: path,
        fromFirestore: (json) => _profileMapper.fromJson(json, uid: user.uid),
      ).timeout(_profileTimeout);
    } on TimeoutException catch (error, stackTrace) {
      developer.log(
        'Timeout ao validar perfil do utilizador.',
        name: 'AuthRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      return;
    } on FirebaseException catch (error, stackTrace) {
      developer.log(
        'Falha ao validar perfil do utilizador.',
        name: 'AuthRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      return;
    }
    if (profile != null) {
      return;
    }
    developer.log(
      'Perfil não encontrado. A criar perfil base para ${user.uid}.',
      name: 'AuthRepositoryImpl',
    );
    final createdProfile = _buildDefaultProfile(user, role);
    try {
      await _firestoreService.setDocument(
        path: path,
        value: createdProfile,
        toFirestore: _profileMapper.toCreateJson,
      ).timeout(_profileTimeout);
    } on TimeoutException catch (error, stackTrace) {
      developer.log(
        'Timeout ao criar perfil base a partir de claims.',
        name: 'AuthRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
    } on FirebaseException catch (error, stackTrace) {
      developer.log(
        'Falha ao criar perfil base a partir de claims.',
        name: 'AuthRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  UserProfile _buildDefaultProfile(User user, ProfileRole role) {
    return UserProfile(
      uid: user.uid,
      role: role,
      name: user.displayName ?? user.email ?? '',
      phone: '',
      isActive: true,
    );
  }

  ProfileRole _mapRoleValue(String value) {
    switch (value) {
      case 'client':
        return ProfileRole.client;
      case 'driver':
        return ProfileRole.driver;
      case 'admin':
        return ProfileRole.admin;
    }
    throw UserProfileRoleUnsupportedException(value);
  }

  String _profilePath(String uid) {
    return 'users/$uid';
  }
}
