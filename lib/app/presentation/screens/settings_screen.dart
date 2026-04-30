import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../core/localization/supported_app_locales.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../ui/components/app_button.dart';
import '../navigation/app_navigator_key.dart';
import '../navigation/app_routes.dart';
import '../providers/driver_location_simulation_controller.dart';
import '../providers/language_controller.dart';
import '../../../core/domain/value_objects/money.dart';
import '../providers/display_currency_controller.dart';
import '../../../features/auth/application/providers/auth_domain_providers.dart';
import '../../../features/auth/domain/entities/profile_role.dart';
import '../../../features/auth/presentation/providers/current_user_profile_provider.dart';
import '../../../features/auth/presentation/providers/auth_destination_provider.dart';
import '../../../features/auth/presentation/providers/auth_status_provider.dart';
import '../../../features/onboarding/application/providers/onboarding_domain_providers.dart';
import '../../../features/onboarding/presentation/providers/onboarding_status_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _resetOnboarding(BuildContext context, WidgetRef ref) async {
    developer.log('Pedido para repor onboarding.', name: 'SettingsScreen');
    await ref.read(resetOnboardingProvider)();
    ref.invalidate(onboardingStatusProvider);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).settingsResetDone)),
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    developer.log(
      'A pedir confirmação para terminar sessão.',
      name: 'SettingsScreen',
    );
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.settingsSignOutTitle),
          content: Text(l10n.settingsSignOutDescription),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.settingsSignOutCancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.settingsSignOutAction),
            ),
          ],
        );
      },
    );

    if (shouldSignOut != true || !context.mounted) {
      return;
    }
    await _signOut(context, ref);
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    developer.log('Pedido para terminar sessão.', name: 'SettingsScreen');
    unawaited(
      showDialog<void>(
        context: context,
        useRootNavigator: true,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            content: Row(
              children: [
                const SizedBox(
                  width: AppSpacing.s24,
                  height: AppSpacing.s24,
                  child: CircularProgressIndicator(),
                ),
                const SizedBox(width: AppSpacing.s16),
                Expanded(child: Text(l10n.settingsSignOutLoading)),
              ],
            ),
          );
        },
      ),
    );
    try {
      await ref.read(logoutUserProvider)();
      ref.invalidate(authStatusProvider);
      ref.invalidate(authDestinationProvider);
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao terminar sessão.',
        name: 'SettingsScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.settingsSignOutError)));
      }
    } finally {
      final navigator = AppNavigatorKey.root.currentState;
      if (navigator == null) {
        developer.log(
          'Navegador raiz indisponível para fechar diálogo de logout.',
          name: 'SettingsScreen',
        );
      } else if (navigator.canPop()) {
        navigator.pop();
      } else {
        developer.log(
          'Sem rotas para fechar após logout.',
          name: 'SettingsScreen',
        );
      }
    }
  }

  Future<void> _openChangePassword(BuildContext context) async {
    developer.log(
      'A navegar para alteração de palavra-passe.',
      name: 'SettingsScreen',
    );
    await Navigator.of(context).pushNamed(AppRoutes.changePassword);
  }

  String _currencyLabel(AppLocalizations l10n, CurrencyCode currency) {
    switch (currency) {
      case CurrencyCode.cve:
        return l10n.settingsCurrencyCve;
      case CurrencyCode.eur:
        return l10n.settingsCurrencyEur;
      case CurrencyCode.usd:
        return l10n.settingsCurrencyUsd;
      case CurrencyCode.gbp:
      case CurrencyCode.jpy:
      case CurrencyCode.bhd:
        return currency.code;
    }
  }

  String _languageLabel(AppLocalizations l10n, Locale locale) {
    final languageCode = locale.languageCode.toLowerCase();
    if (languageCode == 'en') {
      return l10n.settingsLanguageEnglish;
    }
    if (languageCode == 'es') {
      return l10n.settingsLanguageSpanish;
    }
    return l10n.settingsLanguagePortuguesePortugal;
  }

  Widget _buildLanguageSelector(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final languageState = ref.watch(languageControllerProvider);
    final overrideLocale = languageState.valueOrNull;
    final effectiveLocale = ref.watch(effectiveAppLocaleProvider);
    final selectedLocale = overrideLocale ?? effectiveLocale;
    const selectableLocales = <Locale>[
      SupportedAppLocales.english,
      SupportedAppLocales.portuguesePortugal,
      SupportedAppLocales.spanish,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.settingsLanguageSectionTitle, style: AppTypography.title),
        const SizedBox(height: AppSpacing.s8),
        Text(
          l10n.settingsLanguageSectionDescription,
          style: AppTypography.body,
        ),
        const SizedBox(height: AppSpacing.s12),
        DropdownButtonFormField<Locale>(
          initialValue: selectedLocale,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          items: selectableLocales
              .map(
                (locale) => DropdownMenuItem<Locale>(
                  value: locale,
                  child: Text(_languageLabel(l10n, locale)),
                ),
              )
              .toList(),
          onChanged: languageState.isLoading
              ? null
              : (locale) {
                  if (locale == null) {
                    return;
                  }
                  developer.log(
                    'Seleção de idioma: $locale.',
                    name: 'SettingsScreen',
                  );
                  ref
                      .read(languageControllerProvider.notifier)
                      .setLanguage(locale);
                },
        ),
        const SizedBox(height: AppSpacing.s8),
        Text(
          overrideLocale == null
              ? l10n.settingsLanguageFollowingDevice(
                  _languageLabel(l10n, effectiveLocale),
                )
              : l10n.settingsLanguageManualOverride(
                  _languageLabel(l10n, overrideLocale),
                ),
          style: AppTypography.caption,
        ),
        const SizedBox(height: AppSpacing.s8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: overrideLocale == null || languageState.isLoading
                ? null
                : () async {
                    await ref
                        .read(languageControllerProvider.notifier)
                        .resetToDeviceLanguage();
                    if (!context.mounted) {
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.settingsLanguageResetToDeviceDone),
                      ),
                    );
                  },
            child: Text(l10n.settingsLanguageResetToDeviceAction),
          ),
        ),
      ],
    );
  }

  Widget _buildCurrencySelector(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(displayCurrencyControllerProvider);
    final current = state.valueOrNull ?? CurrencyCode.cve;
    const selectableCurrencies = <CurrencyCode>[
      CurrencyCode.cve,
      CurrencyCode.eur,
      CurrencyCode.usd,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.settingsCurrencySectionTitle, style: AppTypography.title),
        const SizedBox(height: AppSpacing.s8),
        Text(
          l10n.settingsCurrencySectionDescription,
          style: AppTypography.body,
        ),
        const SizedBox(height: AppSpacing.s12),
        DropdownButtonFormField<CurrencyCode>(
          initialValue: current,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          items: selectableCurrencies
              .map(
                (currency) => DropdownMenuItem<CurrencyCode>(
                  value: currency,
                  child: Text(_currencyLabel(l10n, currency)),
                ),
              )
              .toList(),
          onChanged: state.isLoading
              ? null
              : (currency) {
                  if (currency == null) {
                    return;
                  }
                  developer.log(
                    'Seleção de moeda de visualização: ${currency.code}.',
                    name: 'SettingsScreen',
                  );
                  ref
                      .read(displayCurrencyControllerProvider.notifier)
                      .updateCurrency(currency);
                },
        ),
      ],
    );
  }

  Widget _buildDriverLocationSimulationToggle(
    BuildContext context,
    WidgetRef ref,
  ) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(driverLocationSimulationControllerProvider);
    final isLoading = state.isLoading && !state.hasValue;
    final value = state.valueOrNull ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.settingsDriverLocationSimulationTitle,
          style: AppTypography.title,
        ),
        const SizedBox(height: AppSpacing.s8),
        Text(
          l10n.settingsDriverLocationSimulationDescription,
          style: AppTypography.body,
        ),
        const SizedBox(height: AppSpacing.s12),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settingsDriverLocationSimulationSwitchLabel),
          value: value,
          onChanged: isLoading
              ? null
              : (enabled) {
                  developer.log(
                    'Toggle simulação de localização alterado para $enabled.',
                    name: 'SettingsScreen',
                  );
                  ref
                      .read(driverLocationSimulationControllerProvider.notifier)
                      .setEnabled(enabled);
                },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(currentUserProfileProvider).valueOrNull;
    final showClientSupportChat = profile?.role == ProfileRole.client;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.s24),
          children: [
            Text(l10n.settingsDescription, style: AppTypography.body),
            const SizedBox(height: AppSpacing.s24),
            _buildLanguageSelector(context, ref),
            const SizedBox(height: AppSpacing.s24),
            _buildCurrencySelector(context, ref),
            const SizedBox(height: AppSpacing.s24),
            Text(l10n.settingsAccountSection, style: AppTypography.title),
            const SizedBox(height: AppSpacing.s12),
            AppPrimaryButton(
              label: l10n.settingsChangePasswordAction,
              onPressed: () => _openChangePassword(context),
            ),
            if (showClientSupportChat) ...[
              const SizedBox(height: AppSpacing.s12),
              AppPrimaryButton(
                label: l10n.settingsSupportChatAction,
                onPressed: () => Navigator.of(
                  context,
                ).pushNamed(AppRoutes.clientSupportChat),
              ),
            ],
            const SizedBox(height: AppSpacing.s12),
            AppPrimaryButton(
              label: l10n.settingsSignOutAction,
              onPressed: () => _confirmSignOut(context, ref),
            ),
            const SizedBox(height: AppSpacing.s24),
            if (kDebugMode) ...[
              Text(l10n.settingsDeveloperSection, style: AppTypography.title),
              const SizedBox(height: AppSpacing.s12),
              _buildDriverLocationSimulationToggle(context, ref),
              const SizedBox(height: AppSpacing.s12),
              AppPrimaryButton(
                label: l10n.settingsResetOnboarding,
                onPressed: () => _resetOnboarding(context, ref),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
