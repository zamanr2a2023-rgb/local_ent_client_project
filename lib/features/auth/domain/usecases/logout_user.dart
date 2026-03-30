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
  }) : _signOut = signOut,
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

  static const Duration _driverCleanupTimeout = Duration(seconds: 5);
  static const Duration _notificationTokenRemovalTimeout = Duration(
    seconds: 5,
  );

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
        await _signOut();
        return;
      }
      ProfileRole? role;
      try {
        role = await _getProfileRole();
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
        await _runBestEffortStep(
          operationName: 'limpar sessão do motorista',
          timeout: _driverCleanupTimeout,
          action: () => _cleanupDriverSession(userId),
        );
      }
      developer.log(
        'A remover token de notificações antes do logout.',
        name: 'LogoutUser',
      );
      await _runBestEffortStep(
        operationName: 'remover token de notificações',
        timeout: _notificationTokenRemovalTimeout,
        action: () => _removeNotificationToken(userId: userId),
      );
      await _signOut();
    } finally {
      _isRunning = false;
    }
  }

  Future<void> _runBestEffortStep({
    required String operationName,
    required Duration timeout,
    required Future<void> Function() action,
  }) async {
    try {
      await action().timeout(timeout);
    } on TimeoutException catch (error, stackTrace) {
      developer.log(
        'Timeout ao $operationName. O logout vai continuar.',
        name: 'LogoutUser',
        error: error,
        stackTrace: stackTrace,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao $operationName. O logout vai continuar.',
        name: 'LogoutUser',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
