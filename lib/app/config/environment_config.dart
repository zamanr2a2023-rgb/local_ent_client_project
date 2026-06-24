import 'env.dart';
import 'environment_flavor_resolver.dart';
import 'google_maps_api_key_resolver.dart';
import 'native_environment_flavor_resolver.dart';
import 'native_google_maps_api_key_resolver.dart';

enum EnvironmentFlavor { dev, prod }

class EnvironmentConfig {
  const EnvironmentConfig._();

  static const String _compiledFlavorName = String.fromEnvironment(
    'APP_FLAVOR',
    defaultValue: String.fromEnvironment('FLAVOR', defaultValue: 'prod'),
  );
  static String? _runtimeFlavorName;
  static String? _runtimeGoogleMapsApiKey;

  static String get flavorName => _runtimeFlavorName ?? _compiledFlavorName;

  static const String _defaultRealtimeDatabaseUrlDev =
      'https://local-transport-482015-default-rtdb.europe-west1.firebasedatabase.app';
  static const String _defaultRealtimeDatabaseUrlProd =
      'https://local-transport-prod-default-rtdb.europe-west1.firebasedatabase.app';

  static EnvironmentFlavor get flavor {
    switch (flavorName) {
      case 'dev':
        return EnvironmentFlavor.dev;
      case 'prod':
        return EnvironmentFlavor.prod;
      default:
        return EnvironmentFlavor.prod;
    }
  }

  static const String _googleMapsApiKeyDev = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY_DEV',
  );
  static const String _googleMapsApiKeyProd = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY_PROD',
  );
  static const String _googleDirectionsApiKeyDev = String.fromEnvironment(
    'GOOGLE_DIRECTIONS_API_KEY_DEV',
  );
  static const String _googleDirectionsApiKeyProd = String.fromEnvironment(
    'GOOGLE_DIRECTIONS_API_KEY_PROD',
  );
  static const String _realtimeDatabaseUrlDev = String.fromEnvironment(
    'REALTIME_DATABASE_URL_DEV',
  );
  static const String _realtimeDatabaseUrlProd = String.fromEnvironment(
    'REALTIME_DATABASE_URL_PROD',
  );
  static const bool useFirebaseEmulators = bool.fromEnvironment(
    'USE_FIREBASE_EMULATORS',
  );
  static const String firebaseEmulatorProjectId = String.fromEnvironment(
    'FIREBASE_EMULATOR_PROJECT_ID',
    defaultValue: 'demo-local-transport',
  );
  static const String firebaseEmulatorHost = String.fromEnvironment(
    'FIREBASE_EMULATOR_HOST',
  );
  static const int firebaseAuthEmulatorPort = int.fromEnvironment(
    'FIREBASE_AUTH_EMULATOR_PORT',
    defaultValue: 9099,
  );
  static const int firestoreEmulatorPort = int.fromEnvironment(
    'FIRESTORE_EMULATOR_PORT',
    defaultValue: 8080,
  );
  static const int realtimeDatabaseEmulatorPort = int.fromEnvironment(
    'FIREBASE_DATABASE_EMULATOR_PORT',
    defaultValue: 9000,
  );
  static const int functionsEmulatorPort = int.fromEnvironment(
    'FIREBASE_FUNCTIONS_EMULATOR_PORT',
    defaultValue: 5001,
  );
  static const int storageEmulatorPort = int.fromEnvironment(
    'FIREBASE_STORAGE_EMULATOR_PORT',
    defaultValue: 9199,
  );
  static const bool disableFirestorePersistence = bool.fromEnvironment(
    'DISABLE_FIRESTORE_PERSISTENCE',
  );
  static const bool skipFirebaseAppCheck = bool.fromEnvironment(
    'SKIP_FIREBASE_APP_CHECK',
  );
  static const bool skipFirebaseMessagingInitialization = bool.fromEnvironment(
    'SKIP_FIREBASE_MESSAGING_INITIALIZATION',
  );
  static const bool skipAppTelemetry = bool.fromEnvironment(
    'SKIP_APP_TELEMETRY',
  );

  static Future<void> initialize({
    EnvironmentFlavorResolver flavorResolver =
        const NativeEnvironmentFlavorResolver(),
    GoogleMapsApiKeyResolver googleMapsApiKeyResolver =
        const NativeGoogleMapsApiKeyResolver(),
  }) async {
    final resolvedFlavorName = await flavorResolver.resolveFlavorName();
    if (resolvedFlavorName == null || resolvedFlavorName.isEmpty) {
      _runtimeFlavorName = null;
    } else {
      _runtimeFlavorName = resolvedFlavorName;
    }
    final nativeGoogleMapsApiKey = await googleMapsApiKeyResolver
        .resolveGoogleMapsApiKey();
    final trimmedNativeGoogleMapsApiKey = nativeGoogleMapsApiKey?.trim();
    _runtimeGoogleMapsApiKey =
        trimmedNativeGoogleMapsApiKey == null ||
            trimmedNativeGoogleMapsApiKey.isEmpty
        ? null
        : trimmedNativeGoogleMapsApiKey;
  }

  static bool get isDev => flavor == EnvironmentFlavor.dev;

  static String get googleMapsApiKey {
    final flavorKey = _valueForFlavor(
      _googleMapsApiKeyDev,
      _googleMapsApiKeyProd,
    );
    if (flavorKey.isNotEmpty) {
      return flavorKey;
    }
    if (Env.googleMapsApiKey.isNotEmpty) {
      return Env.googleMapsApiKey;
    }
    final nativeApiKey = _runtimeGoogleMapsApiKey;
    if (nativeApiKey != null && nativeApiKey.isNotEmpty) {
      return nativeApiKey;
    }
    return '';
  }

  static String get realtimeDatabaseUrl {
    final flavorUrl = _valueForFlavor(
      _realtimeDatabaseUrlDev,
      _realtimeDatabaseUrlProd,
    );
    if (flavorUrl.isNotEmpty) {
      return flavorUrl;
    }
    if (Env.realtimeDatabaseUrl.isNotEmpty) {
      return Env.realtimeDatabaseUrl;
    }
    return _valueForFlavor(
      _defaultRealtimeDatabaseUrlDev,
      _defaultRealtimeDatabaseUrlProd,
    );
  }

  static String get googleDirectionsApiKey {
    final flavorKey = _valueForFlavor(
      _googleDirectionsApiKeyDev,
      _googleDirectionsApiKeyProd,
    );
    if (flavorKey.isNotEmpty) {
      return flavorKey;
    }
    if (Env.googleDirectionsApiKey.isNotEmpty) {
      return Env.googleDirectionsApiKey;
    }
    return googleMapsApiKey;
  }

  static String _valueForFlavor(String devValue, String prodValue) {
    if (flavor == EnvironmentFlavor.dev) {
      return devValue;
    }
    return prodValue;
  }

  static void debugResetForTests() {
    _runtimeFlavorName = null;
    _runtimeGoogleMapsApiKey = null;
  }
}
