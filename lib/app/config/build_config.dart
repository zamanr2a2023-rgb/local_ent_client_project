import 'package:flutter/foundation.dart';

class BuildConfig {
  const BuildConfig._();

  static const bool enableGoogleMaps = bool.fromEnvironment(
    'ENABLE_GOOGLE_MAPS',
    defaultValue: !kIsWeb,
  );
}
