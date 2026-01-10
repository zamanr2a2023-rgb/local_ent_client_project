import 'dart:developer';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations_ext.dart';
import '../../theme/semantic/app_spacing_semantics.dart';
import '../../widgets/app_bottom_sheet.dart';
import '../../widgets/app_button.dart';
import '../controller/home_trip_controller.dart';

class CancelConfirmSheet extends StatelessWidget {
  const CancelConfirmSheet({
    super.key,
    required this.policy,
  });

  final HomeTripCancellationPolicy? policy;

  static Future<bool?> show({
    required BuildContext context,
    required HomeTripCancellationPolicy? policy,
  }) {
    log(
      'CancelConfirmSheet: presenting cancellation confirmation.',
      name: 'CancelConfirmSheet',
    );
    return AppBottomSheet.show<bool>(
      context: context,
      title: context.l10n.cancelRequestConfirmTitle,
      subtitle: context.l10n.cancelRequestConfirmMessage,
      child: CancelConfirmSheet(policy: policy),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final policyMessage = _policyMessage(context);

    return Padding(
      padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (policyMessage != null)
            Text(
              policyMessage,
              style: textTheme.bodySmall,
            ),
          if (policyMessage != null)
            SizedBox(height: AppSpacingSemantics.gapSection),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: context.l10n.cancelRequestKeepCta,
                  variant: AppButtonVariant.secondary,
                  isFullWidth: true,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ),
              SizedBox(width: AppSpacingSemantics.gapInline),
              Expanded(
                child: AppButton(
                  label: context.l10n.cancelRequestConfirmCta,
                  variant: AppButtonVariant.danger,
                  isFullWidth: true,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String? _policyMessage(BuildContext context) {
    if (policy == null) {
      return context.l10n.cancelRequestPolicyUnavailableMessage;
    }
    final minutes = policy!.freeCancellationWindow.inMinutes;
    final durationLabel = context.l10n.durationMinutesValue(minutes);
    return context.l10n.cancelRequestPolicyWindowMessage(durationLabel);
  }
}
