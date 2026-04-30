import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import 'supported_app_locales.dart';

Locale resolveSupportedAppLocale(Locale locale) {
  final languageCode = locale.languageCode.toLowerCase();
  if (languageCode == 'pt') {
    return SupportedAppLocales.portuguesePortugal;
  }
  if (languageCode == 'en') {
    return SupportedAppLocales.english;
  }
  if (languageCode == 'es') {
    return SupportedAppLocales.spanish;
  }
  return SupportedAppLocales.portuguesePortugal;
}

Locale resolveAppLocaleFromDevice(List<Locale>? deviceLocales) {
  developer.log(
    'Sem override de idioma. A usar pt_PT como locale primário.',
    name: 'AppLocaleResolution',
  );
  return SupportedAppLocales.portuguesePortugal;
}

Locale? parsePersistedLocaleOverride(String? raw) {
  if (raw == null) {
    return null;
  }
  final value = raw.trim();
  if (value.isEmpty) {
    return null;
  }
  final normalized = value.replaceAll('-', '_');
  final parts = normalized.split('_');
  final languageCode = parts.first.toLowerCase();
  final countryCode = parts.length > 1 ? parts[1].toUpperCase() : null;
  return resolveSupportedAppLocale(Locale(languageCode, countryCode));
}

String encodeLocaleOverride(Locale locale) {
  final resolved = resolveSupportedAppLocale(locale);
  if (resolved.countryCode == null || resolved.countryCode!.isEmpty) {
    return resolved.languageCode;
  }
  return '${resolved.languageCode}_${resolved.countryCode}';
}
