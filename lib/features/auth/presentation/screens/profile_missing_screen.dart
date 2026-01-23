import 'package:flutter/material.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';

class ProfileMissingScreen extends StatelessWidget {
  const ProfileMissingScreen({
    required this.onRetry,
    required this.onSignOut,
    super.key,
  });

  final VoidCallback onRetry;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                  l10n.profileMissingTitle,
                  style: AppTypography.headline,
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.profileMissingDescription,
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppSpacing.s24),
                _StepItem(text: l10n.profileMissingStepOne),
                const SizedBox(height: AppSpacing.s12),
                _StepItem(text: l10n.profileMissingStepTwo),
                const SizedBox(height: AppSpacing.s12),
                _StepItem(text: l10n.profileMissingStepThree),
                const SizedBox(height: AppSpacing.s24),
                AppPrimaryButton(
                  label: l10n.profileMissingPrimaryAction,
                  onPressed: () => onSignOut(),
                ),
                const SizedBox(height: AppSpacing.s12),
                TextButton(
                  onPressed: onRetry,
                  child: Text(
                    l10n.profileMissingSecondaryAction,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.brand,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  const _StepItem({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: AppSpacing.s4),
          child: Icon(
            Icons.circle,
            size: AppSpacing.s8,
            color: AppColors.brand,
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Text(
            text,
            style: AppTypography.body,
          ),
        ),
      ],
    );
  }
}
