import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

import '../../../app/config/app_config.dart';

class FunctionsService {
  FunctionsService(this._functions, {required AppConfig appConfig})
    : _appConfig = appConfig;

  final FirebaseFunctions _functions;
  final AppConfig _appConfig;
  static const Map<String, String> _callableRegions = {
    'requestTrip': 'europe-southwest1',
    'adminDeleteUser': 'europe-southwest1',
    'setManagerPermissions': 'europe-southwest1',
    'createTransportType': 'europe-southwest1',
    'updateTransportType': 'europe-southwest1',
    'saveAdminTariff': 'europe-southwest1',
    'resolveAuditAdminEmails': 'europe-southwest1',
    'resolveAuditSubjectIdentities': 'europe-southwest1',
    'requestPasswordHelp': 'europe-southwest1',
    'resolvePasswordHelpRequest': 'europe-southwest1',
    'retryTripPayment': 'europe-southwest1',
    'saveTripPackageTemplate': 'europe-southwest1',
    'archiveTripPackageTemplate': 'europe-southwest1',
    'deleteTripPackageTemplate': 'europe-southwest1',
    'publishTripPackageDepartureMeetingPoint': 'europe-southwest1',
    'cancelTripPackageDeparture': 'europe-southwest1',
    'confirmTripPackageBooking': 'europe-southwest1',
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
    debugPrint(
      'FunctionsService: a chamar $name'
      '${region == null ? '' : ' na região $region'}.',
    );
    final functions = _resolveFunctionsInstance(region);
    final callable = functions.httpsCallable(name);
    final result = await callable.call<T>(parameters);
    return result.data;
  }

  FirebaseFunctions _resolveFunctionsInstance(String? region) {
    final functions = region == null
        ? _functions
        : FirebaseFunctions.instanceFor(
            app: _functions.app,
            region: region,
          );
    final emulatorConfig = _appConfig.firebaseEmulatorConfig;
    if (_appConfig.useFirebaseEmulators && emulatorConfig != null) {
      functions.useFunctionsEmulator(
        emulatorConfig.host,
        emulatorConfig.functionsPort,
      );
    }
    return functions;
  }
}
