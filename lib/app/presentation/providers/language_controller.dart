import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_locale_resolution.dart';
import '../../../core/localization/app_locale_runtime.dart';
import '../../../core/localization/supported_app_locales.dart';
import '../../../core/services/providers/language_preferences_service_provider.dart';

final languageControllerProvider =
    AsyncNotifierProvider<LanguageController, Locale?>(
      LanguageController.new,
    );

final effectiveAppLocaleProvider = Provider<Locale>((ref) {
  final overrideLocale = ref.watch(languageControllerProvider).valueOrNull;
  if (overrideLocale != null) {
    return resolveSupportedAppLocale(overrideLocale);
  }
  return resolveAppLocaleFromDevice(
    WidgetsBinding.instance.platformDispatcher.locales,
  );
});

class LanguageController extends AsyncNotifier<Locale?> {
  @override
  Future<Locale?> build() async {
    final preferencesService = ref.read(languagePreferencesServiceProvider);
    final overrideLocale = await preferencesService.readOverride();
    final effectiveLocale = overrideLocale ?? _resolveDeviceLocale();
    AppLocaleRuntime.setEffectiveLocale(effectiveLocale);
    developer.log(
      'Idioma inicial resolvido: '
      'override=${overrideLocale ?? 'null'}, '
      'effective=$effectiveLocale.',
      name: 'LanguageController',
    );
    return overrideLocale;
  }

  Future<void> setLanguage(Locale locale) async {
    final resolved = resolveSupportedAppLocale(locale);
    developer.log(
      'Pedido para definir idioma manual: $resolved.',
      name: 'LanguageController',
    );
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final preferencesService = ref.read(languagePreferencesServiceProvider);
      await preferencesService.writeOverride(resolved);
      AppLocaleRuntime.setEffectiveLocale(resolved);
      return resolved;
    });
  }

  Future<void> resetToDeviceLanguage() async {
    developer.log(
      'Pedido para repor idioma para o do dispositivo.',
      name: 'LanguageController',
    );
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final preferencesService = ref.read(languagePreferencesServiceProvider);
      await preferencesService.clearOverride();
      final resolved = _resolveDeviceLocale();
      AppLocaleRuntime.setEffectiveLocale(resolved);
      return null;
    });
  }

  Locale _resolveDeviceLocale() {
    final platformLocales = WidgetsBinding.instance.platformDispatcher.locales;
    if (platformLocales.isEmpty) {
      return SupportedAppLocales.portuguesePortugal;
    }
    return resolveAppLocaleFromDevice(platformLocales);
  }
}
