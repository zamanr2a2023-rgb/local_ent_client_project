import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import 'api_language_tag_mapper.dart';
import 'app_locale_resolution.dart';
import 'supported_app_locales.dart';

class AppLocaleRuntime {
  AppLocaleRuntime._();

  static Locale _effectiveLocale = SupportedAppLocales.portuguesePortugal;

  static Locale get effectiveLocale => _effectiveLocale;

  static String get apiLanguageTag => ApiLanguageTagMapper.toTag(
    _effectiveLocale,
  );

  static void setEffectiveLocale(Locale locale) {
    final resolved = resolveSupportedAppLocale(locale);
    if (_effectiveLocale == resolved) {
      return;
    }
    _effectiveLocale = resolved;
    developer.log(
      'Locale efetivo atualizado para $_effectiveLocale.',
      name: 'AppLocaleRuntime',
    );
  }
}
