import 'dart:async';
import 'dart:developer' as developer;

import '../entities/profile_role.dart';
import 'get_current_user_id.dart';
import 'get_profile_role.dart';
import '../../../driver/domain/usecases/cleanup_driver_session.dart';
import '../../../notifications/domain/usecases/remove_notification_token.dart';
import 'sign_out.dart';

class LogoutUser {
  LogoutUser({
    required SignOut signOut,
    required GetProfileRole getProfileRole,
    required GetCurrentUserId getCurrentUserId,
    required CleanupDriverSession cleanupDriverSession,
    required RemoveNotificationToken removeNotificationToken,
  })  : _signOut = signOut,
        _getProfileRole = getProfileRole,
        _getCurrentUserId = getCurrentUserId,
        _cleanupDriverSession = cleanupDriverSession,
        _removeNotificationToken = removeNotificationToken;

  final SignOut _signOut;
  final GetProfileRole _getProfileRole;
  final GetCurrentUserId _getCurrentUserId;
  final CleanupDriverSession _cleanupDriverSession;
  final RemoveNotificationToken _removeNotificationToken;
  bool _isRunning = false;
  static const Duration _roleTimeout = Duration(seconds: 5);
  static const Duration _cleanupTimeout = Duration(seconds: 5);
  static const Duration _signOutTimeout = Duration(seconds: 6);
  static const Duration _tokenTimeout = Duration(seconds: 5);

  Future<void> call() async {
    if (_isRunning) {
      developer.log(
        'Logout já em curso. Pedido repetido ignorado.',
        name: 'LogoutUser',
      );
      return;
    }
    _isRunning = true;
    final userId = _getCurrentUserId();
    try {
      if (userId == null) {
        developer.log(
          'Sem utilizador autenticado para terminar sessão.',
          name: 'LogoutUser',
        );
        await _signOut().timeout(_signOutTimeout);
        return;
      }
      ProfileRole? role;
      try {
        role = await _getProfileRole().timeout(_roleTimeout);
      } on TimeoutException catch (error, stackTrace) {
        developer.log(
          'Timeout ao obter papel durante logout.',
          name: 'LogoutUser',
          error: error,
          stackTrace: stackTrace,
        );
      } catch (error, stackTrace) {
        developer.log(
          'Falha ao obter papel durante logout.',
          name: 'LogoutUser',
          error: error,
          stackTrace: stackTrace,
        );
      }
      if (role == ProfileRole.driver) {
        developer.log(
          'A executar limpeza de sessão do motorista.',
          name: 'LogoutUser',
        );
        try {
          await _cleanupDriverSession(userId).timeout(_cleanupTimeout);
        } on TimeoutException catch (error, stackTrace) {
          developer.log(
            'Timeout ao limpar sessão do motorista.',
            name: 'LogoutUser',
            error: error,
            stackTrace: stackTrace,
          );
        } catch (error, stackTrace) {
          developer.log(
            'Falha ao limpar sessão do motorista.',
            name: 'LogoutUser',
            error: error,
            stackTrace: stackTrace,
          );
        }
      }
      developer.log(
        'A remover token de notificações antes do logout.',
        name: 'LogoutUser',
      );
      try {
        await _removeNotificationToken(userId: userId).timeout(_tokenTimeout);
      } on TimeoutException catch (error, stackTrace) {
        developer.log(
          'Timeout ao remover token de notificações.',
          name: 'LogoutUser',
          error: error,
          stackTrace: stackTrace,
        );
      } catch (error, stackTrace) {
        developer.log(
          'Falha ao remover token de notificações.',
          name: 'LogoutUser',
          error: error,
          stackTrace: stackTrace,
        );
      }
      await _signOut().timeout(_signOutTimeout);
    } finally {
      _isRunning = false;
    }
  }
}
