import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../localization/app_locale_resolution.dart';

class LanguagePreferencesService {
  static const String _localeOverrideKey = 'appLanguageLocaleOverride';

  Future<Locale?> readOverride() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_localeOverrideKey);
    final parsed = parsePersistedLocaleOverride(raw);
    if (parsed == null) {
      developer.log(
        'Sem override de idioma persistido. A seguir idioma do dispositivo.',
        name: 'LanguagePreferencesService',
      );
      return null;
    }
    developer.log(
      'Override de idioma carregado: $parsed.',
      name: 'LanguagePreferencesService',
    );
    return parsed;
  }

  Future<void> writeOverride(Locale locale) async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = encodeLocaleOverride(locale);
    await preferences.setString(_localeOverrideKey, encoded);
    developer.log(
      'Override de idioma guardado: $encoded.',
      name: 'LanguagePreferencesService',
    );
  }

  Future<void> clearOverride() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_localeOverrideKey);
    developer.log(
      'Override de idioma removido. App volta a seguir dispositivo.',
      name: 'LanguagePreferencesService',
    );
  }
}
