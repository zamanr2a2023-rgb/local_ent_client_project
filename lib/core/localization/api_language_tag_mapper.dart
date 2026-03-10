import 'package:flutter/material.dart';

import 'app_locale_resolution.dart';
import 'supported_app_locales.dart';

class ApiLanguageTagMapper {
  const ApiLanguageTagMapper._();

  static String toTag(Locale locale) {
    final resolved = resolveSupportedAppLocale(locale);
    if (resolved == SupportedAppLocales.english) {
      return 'en';
    }
    if (resolved == SupportedAppLocales.spanish) {
      return 'es';
    }
    return 'pt-PT';
  }
}
