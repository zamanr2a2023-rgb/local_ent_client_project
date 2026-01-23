import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../ui/components/app_button.dart';
import '../../../features/onboarding/domain/providers/onboarding_domain_providers.dart';
import '../../../features/onboarding/presentation/providers/onboarding_status_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _resetOnboarding(BuildContext context, WidgetRef ref) async {
    developer.log(
      'Pedido para repor onboarding.',
      name: 'SettingsScreen',
    );
    await ref.read(resetOnboardingProvider)();
    ref.invalidate(onboardingStatusProvider);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).settingsResetDone)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.settingsDescription,
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.s24),
              if (kDebugMode) ...[
                Text(
                  l10n.settingsDeveloperSection,
                  style: AppTypography.title,
                ),
                const SizedBox(height: AppSpacing.s12),
                AppPrimaryButton(
                  label: l10n.settingsResetOnboarding,
                  onPressed: () => _resetOnboarding(context, ref),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
