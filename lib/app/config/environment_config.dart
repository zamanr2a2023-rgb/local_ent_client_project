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

  static String _valueForFlavor(String devValue, String prodValue) {
    if (flavor == EnvironmentFlavor.dev) {
      return devValue;
    }
    return prodValue;
  }
}
