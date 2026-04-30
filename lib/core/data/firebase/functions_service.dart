import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

import '../../../app/config/app_config.dart';

typedef AuthSessionSynchronizer =
    Future<FunctionsAuthSession> Function({required bool forceRefresh});

typedef FunctionsCallableInvoker =
    Future<T?> Function<T>({
      required String name,
      String? region,
      Map<String, dynamic>? parameters,
    });

typedef FunctionsAuthenticationFailureHandler = Future<void> Function();

class FunctionsAuthSession {
  const FunctionsAuthSession({
    required this.uid,
    required this.hasToken,
  });

  const FunctionsAuthSession.unauthenticated() : uid = null, hasToken = false;

  final String? uid;
  final bool hasToken;

  bool get isAuthenticated => (uid?.isNotEmpty ?? false) && hasToken;
}

class FunctionsService {
  FunctionsService(
    FirebaseFunctions? functions, {
    required AppConfig appConfig,
    required AuthSessionSynchronizer authSessionSynchronizer,
    FunctionsAuthenticationFailureHandler? onAuthenticationFailure,
    FunctionsCallableInvoker? callableInvoker,
  }) : _authSessionSynchronizer = authSessionSynchronizer,
       _onAuthenticationFailure = onAuthenticationFailure,
       _callableInvoker =
           callableInvoker ??
           _buildCallableInvoker(
             functions: functions,
             appConfig: appConfig,
           ),
       assert(
         functions != null || callableInvoker != null,
         'FunctionsService requer FirebaseFunctions real ou callableInvoker.',
       );

  final AuthSessionSynchronizer _authSessionSynchronizer;
  final FunctionsAuthenticationFailureHandler? _onAuthenticationFailure;
  final FunctionsCallableInvoker _callableInvoker;
  static const Map<String, String> _callableRegions = {
    'requestTrip': 'europe-southwest1',
    'adminDeleteUser': 'europe-southwest1',
    'adminUpdateUserPassword': 'europe-southwest1',
    'setManagerPermissions': 'europe-southwest1',
    'createTransportType': 'europe-southwest1',
    'updateTransportType': 'europe-southwest1',
    'saveAdminTariff': 'europe-southwest1',
    'resolveAuditAdminEmails': 'europe-southwest1',
    'resolveAuditSubjectIdentities': 'europe-southwest1',
    'requestSupportTicket': 'europe-southwest1',
    'requestPasswordHelp': 'europe-southwest1',
    'resolvePasswordHelpRequest': 'europe-southwest1',
    'sendSupportChatMessage': 'europe-southwest1',
    'sendSupportTicketMessage': 'europe-southwest1',
    'sendTripChatMessage': 'europe-southwest1',
    'retryTripPayment': 'europe-southwest1',
    'saveTripPackageTemplate': 'europe-southwest1',
    'archiveTripPackageTemplate': 'europe-southwest1',
    'deleteTripPackageTemplate': 'europe-southwest1',
    'publishTripPackageDepartureMeetingPoint': 'europe-southwest1',
    'cancelTripPackageDeparture': 'europe-southwest1',
    'confirmTripPackageBooking': 'europe-southwest1',
    'approveTripPackageBooking': 'europe-southwest1',
    'rejectTripPackageBooking': 'europe-southwest1',
    'cancelTripPackageBooking': 'europe-southwest1',
    'transitionTripState': 'europe-southwest1',
    'cancelTrip': 'europe-southwest1',
    'requestTripExtension': 'europe-southwest1',
    'respondTripExtension': 'europe-southwest1',
    'closeTripExtensionFlow': 'europe-southwest1',
    'endTripExtensionEarly': 'europe-southwest1',
    'handleTripFinancialAction': 'europe-southwest1',
    'reviewOperationalIncident': 'europe-southwest1',
    'approveOperationalReposition': 'europe-southwest1',
  };

  Future<T?> call<T>({
    required String name,
    Map<String, dynamic>? parameters,
  }) async {
    final region = _callableRegions[name];
    final authSession = await _prepareAuthSession(forceRefresh: false);
    debugPrint(
      'FunctionsService: a chamar $name'
      '${region == null ? '' : ' na região $region'} '
      '(uid=${authSession.uid ?? 'none'}, hasToken=${authSession.hasToken}).',
    );
    try {
      return await _callableInvoker<T>(
        name: name,
        region: region,
        parameters: parameters,
      );
    } on FirebaseFunctionsException catch (error, stackTrace) {
      if (error.code != 'unauthenticated') {
        rethrow;
      }
      debugPrint(
        'FunctionsService: callable $name devolveu unauthenticated '
        '(uid=${authSession.uid ?? 'none'}, hasToken=${authSession.hasToken}). '
        'A refrescar sessão Firebase e a repetir uma vez.',
      );
      debugPrintStack(stackTrace: stackTrace);
      final refreshedSession = await _prepareAuthSession(forceRefresh: true);
      if (!refreshedSession.isAuthenticated) {
        debugPrint(
          'FunctionsService: sessão continua sem autenticação válida para $name '
          'após refresh (uid=${refreshedSession.uid ?? 'none'}, '
          'hasToken=${refreshedSession.hasToken}).',
        );
        await _handleAuthenticationFailure(name);
        rethrow;
      }
      try {
        return await _callableInvoker<T>(
          name: name,
          region: region,
          parameters: parameters,
        );
      } on FirebaseFunctionsException catch (retryError, retryStackTrace) {
        if (retryError.code != 'unauthenticated') {
          rethrow;
        }
        debugPrint(
          'FunctionsService: callable $name continua unauthenticated '
          'após refresh apesar de a sessão local continuar autenticada '
          '(uid=${refreshedSession.uid ?? 'none'}, '
          'hasToken=${refreshedSession.hasToken}). '
          'A sessão local será preservada porque a falha também pode vir de '
          'App Check ou de validação backend.',
        );
        debugPrintStack(stackTrace: retryStackTrace);
        rethrow;
      }
    }
  }

  Future<FunctionsAuthSession> _prepareAuthSession({
    required bool forceRefresh,
  }) async {
    try {
      return await _authSessionSynchronizer(forceRefresh: forceRefresh);
    } catch (error, stackTrace) {
      debugPrint(
        'FunctionsService: falha ao sincronizar sessão Firebase '
        '(forceRefresh=$forceRefresh): $error',
      );
      debugPrintStack(stackTrace: stackTrace);
      return const FunctionsAuthSession.unauthenticated();
    }
  }

  Future<void> _handleAuthenticationFailure(String name) async {
    final handler = _onAuthenticationFailure;
    if (handler == null) {
      return;
    }
    try {
      await handler();
    } catch (error, stackTrace) {
      debugPrint(
        'FunctionsService: falha ao terminar sessão após erro auth em $name: '
        '$error',
      );
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  static FunctionsCallableInvoker _buildCallableInvoker({
    required FirebaseFunctions? functions,
    required AppConfig appConfig,
  }) {
    Future<T?> callableInvoker<T>({
      required String name,
      String? region,
      Map<String, dynamic>? parameters,
    }) {
      final resolvedFunctions = _resolveFunctionsInstance(
        functions: functions,
        appConfig: appConfig,
        region: region,
      );
      final callable = resolvedFunctions.httpsCallable(name);
      return callable.call<T>(parameters).then((result) => result.data);
    }

    return callableInvoker;
  }

  static FirebaseFunctions _resolveFunctionsInstance({
    required FirebaseFunctions? functions,
    required AppConfig appConfig,
    required String? region,
  }) {
    final baseFunctions = functions;
    if (baseFunctions == null) {
      throw StateError(
        'FirebaseFunctions real é obrigatório quando não existe callableInvoker.',
      );
    }
    final resolvedFunctions = region == null
        ? baseFunctions
        : FirebaseFunctions.instanceFor(
            app: baseFunctions.app,
            region: region,
          );
    final emulatorConfig = appConfig.firebaseEmulatorConfig;
    if (appConfig.useFirebaseEmulators && emulatorConfig != null) {
      resolvedFunctions.useFunctionsEmulator(
        emulatorConfig.host,
        emulatorConfig.functionsPort,
      );
    }
    return resolvedFunctions;
  }
}
