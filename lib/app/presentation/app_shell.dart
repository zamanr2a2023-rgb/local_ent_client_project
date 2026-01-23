import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../ui/components/app_bottom_sheet.dart';
import '../ui/components/app_button.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  void _showWelcomeSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    debugPrint('A abrir bottom sheet de boas-vindas.');
    AppBottomSheet.show(
      context: context,
      title: l10n.welcomeSheetTitle,
      description: l10n.welcomeSheetDescription,
      primaryActionLabel: l10n.welcomeSheetPrimaryAction,
      onPrimaryAction: () {
        debugPrint('Utilizador confirmou o bottom sheet de boas-vindas.');
        Navigator.of(context).pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.appShellTitle,
                  style: AppTypography.display,
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.appShellSubtitle,
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppSpacing.s24),
                AppPrimaryButton(
                  label: l10n.appShellPrimaryAction,
                  onPressed: () => _showWelcomeSheet(context),
                ),
                const SizedBox(height: AppSpacing.s16),
                Text(
                  l10n.appShellSecondaryText,
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
