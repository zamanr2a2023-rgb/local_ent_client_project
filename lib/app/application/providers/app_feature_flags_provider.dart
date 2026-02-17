import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/app_feature_flags.dart';

final appFeatureFlagsProvider = Provider<AppFeatureFlags>((ref) {
  const flags = AppFeatureFlags.current;
  developer.log(
    'Feature flags carregadas: '
    'maps=${flags.enableGoogleMaps}, '
    'tripExtensionWindow=${flags.enableTripExtensionWindowPhase}',
    name: 'AppFeatureFlagsProvider',
  );
  return flags;
});
