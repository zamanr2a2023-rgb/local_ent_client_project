import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../preferences/language_preferences_service.dart';

final languagePreferencesServiceProvider = Provider<LanguagePreferencesService>(
  (
    ref,
  ) {
    return LanguagePreferencesService();
  },
);
