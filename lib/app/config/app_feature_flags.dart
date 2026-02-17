import 'package:flutter/foundation.dart';

class AppFeatureFlags {
  const AppFeatureFlags({
    required this.enableGoogleMaps,
    required this.enableTripExtensionWindowPhase,
  });

  static const AppFeatureFlags current = AppFeatureFlags(
    enableGoogleMaps: bool.fromEnvironment(
      'ENABLE_GOOGLE_MAPS',
      defaultValue: !kIsWeb,
    ),
    enableTripExtensionWindowPhase: bool.fromEnvironment(
      'ENABLE_TRIP_EXTENSION_WINDOW_PHASE',
      defaultValue: false,
    ),
  );

  final bool enableGoogleMaps;
  final bool enableTripExtensionWindowPhase;
}
