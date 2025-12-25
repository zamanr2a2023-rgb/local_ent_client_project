import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_bottom_sheet.dart';
import '../../../../app/widgets/app_button.dart';

class TripSafetySheet extends StatelessWidget {
  const TripSafetySheet({super.key});

  static Future<void> show(BuildContext context) {
    final l10n = context.l10n;
    log('TripSafetySheet: opening.', name: 'TripSafetySheet');
    return AppBottomSheet.show<void>(
      context: context,
      title: l10n.safetySheetTitle,
      subtitle: l10n.safetySheetSubtitle,
      child: const TripSafetySheet(),
    );
  }

  Future<void> _callNumber(BuildContext context, String number) async {
    final uri = Uri(scheme: 'tel', path: number);
    log('TripSafetySheet: calling $number.', name: 'TripSafetySheet');
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched) {
      log(
        'TripSafetySheet: failed to launch call for $number.',
        name: 'TripSafetySheet',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final emergencyNumber = l10n.safetyEmergencyNumber;
    final supportNumber = l10n.safetySupportNumber;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            label: l10n.safetyEmergencyCallCta(emergencyNumber),
            variant: AppButtonVariant.danger,
            isFullWidth: true,
            onPressed: () => _callNumber(context, emergencyNumber),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.safetySupportCallCta(supportNumber),
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
            onPressed: () => _callNumber(context, supportNumber),
          ),
        ],
      ),
    );
  }
}
