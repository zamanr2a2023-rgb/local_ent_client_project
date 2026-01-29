import 'env.dart';

enum EnvironmentFlavor { dev, prod }

class EnvironmentConfig {
  const EnvironmentConfig._();

  static const String flavorName = String.fromEnvironment(
    'APP_FLAVOR',
    defaultValue: 'prod',
  );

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
  static const String _legacyGoogleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
  );
  static const String _googleDirectionsApiKeyDev = String.fromEnvironment(
    'GOOGLE_DIRECTIONS_API_KEY_DEV',
  );
  static const String _googleDirectionsApiKeyProd = String.fromEnvironment(
    'GOOGLE_DIRECTIONS_API_KEY_PROD',
  );
  static const String _legacyGoogleDirectionsApiKey = String.fromEnvironment(
    'GOOGLE_DIRECTIONS_API_KEY',
  );
  static const String _realtimeDatabaseUrlDev = String.fromEnvironment(
    'REALTIME_DATABASE_URL_DEV',
  );
  static const String _realtimeDatabaseUrlProd = String.fromEnvironment(
    'REALTIME_DATABASE_URL_PROD',
  );
  static const String _legacyRealtimeDatabaseUrl = String.fromEnvironment(
    'REALTIME_DATABASE_URL',
  );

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
    if (_legacyGoogleMapsApiKey.isNotEmpty) {
      return _legacyGoogleMapsApiKey;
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
    if (_legacyRealtimeDatabaseUrl.isNotEmpty) {
      return _legacyRealtimeDatabaseUrl;
    }
    return '';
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
    if (_legacyGoogleDirectionsApiKey.isNotEmpty) {
      return _legacyGoogleDirectionsApiKey;
    }
    return googleMapsApiKey;
  }

  static String _valueForFlavor(String devValue, String prodValue) {
    if (flavor == EnvironmentFlavor.dev) {
      return devValue;
    }
    return prodValue;
  }
}
