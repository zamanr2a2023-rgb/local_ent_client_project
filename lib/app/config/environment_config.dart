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
  static const String _firebaseProjectIdDev = String.fromEnvironment(
    'FIREBASE_PROJECT_ID_DEV',
  );
  static const String _firebaseProjectIdProd = String.fromEnvironment(
    'FIREBASE_PROJECT_ID_PROD',
  );
  static const String _firebaseApiKeyDev = String.fromEnvironment(
    'FIREBASE_API_KEY_DEV',
  );
  static const String _firebaseApiKeyProd = String.fromEnvironment(
    'FIREBASE_API_KEY_PROD',
  );
  static const String _firebaseMessagingSenderIdDev = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID_DEV',
  );
  static const String _firebaseMessagingSenderIdProd = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID_PROD',
  );
  static const String _firebaseStorageBucketDev = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET_DEV',
  );
  static const String _firebaseStorageBucketProd = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET_PROD',
  );
  static const String _firebaseAndroidAppIdDev = String.fromEnvironment(
    'FIREBASE_ANDROID_APP_ID_DEV',
  );
  static const String _firebaseAndroidAppIdProd = String.fromEnvironment(
    'FIREBASE_ANDROID_APP_ID_PROD',
  );
  static const String _firebaseIosAppIdDev = String.fromEnvironment(
    'FIREBASE_IOS_APP_ID_DEV',
  );
  static const String _firebaseIosAppIdProd = String.fromEnvironment(
    'FIREBASE_IOS_APP_ID_PROD',
  );

  static bool get isDev => flavor == EnvironmentFlavor.dev;

  static String get googleMapsApiKey =>
      _valueForFlavor(_googleMapsApiKeyDev, _googleMapsApiKeyProd);

  static String get firebaseProjectId =>
      _valueForFlavor(_firebaseProjectIdDev, _firebaseProjectIdProd);

  static String get firebaseApiKey =>
      _valueForFlavor(_firebaseApiKeyDev, _firebaseApiKeyProd);

  static String get firebaseMessagingSenderId => _valueForFlavor(
        _firebaseMessagingSenderIdDev,
        _firebaseMessagingSenderIdProd,
      );

  static String get firebaseStorageBucket =>
      _valueForFlavor(_firebaseStorageBucketDev, _firebaseStorageBucketProd);

  static String get firebaseAndroidAppId =>
      _valueForFlavor(_firebaseAndroidAppIdDev, _firebaseAndroidAppIdProd);

  static String get firebaseIosAppId =>
      _valueForFlavor(_firebaseIosAppIdDev, _firebaseIosAppIdProd);

  static String _valueForFlavor(String devValue, String prodValue) {
    if (flavor == EnvironmentFlavor.dev) {
      return devValue;
    }
    return prodValue;
  }
}
