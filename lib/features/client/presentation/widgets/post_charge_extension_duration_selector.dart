import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../trips/domain/services/post_charge_extension_duration_policy.dart';
import '../formatters/post_charge_extension_duration_label_formatter.dart';

class PostChargeExtensionDurationSelector extends StatelessWidget {
  const PostChargeExtensionDurationSelector({
    super.key,
    required this.isSubmitting,
    required this.locale,
    required this.moneyFormatter,
    required this.estimateForMinutes,
    required this.onSelectMinutes,
    required this.onCustomDuration,
  });

  final bool isSubmitting;
  final String locale;
  final CurrencyFormatter moneyFormatter;
  final Money Function(int minutes) estimateForMinutes;
  final ValueChanged<int> onSelectMinutes;
  final VoidCallback onCustomDuration;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: PostChargeExtensionDurationPolicy.suggestedMinutes.map((
            minutes,
          ) {
            final estimate = estimateForMinutes(minutes);
            return _PostChargeExtensionDurationButton(
              durationLabel: formatPostChargeExtensionDurationLabel(
                l10n,
                minutes,
              ),
              amountLabel: moneyFormatter.formatMoney(
                estimate,
                locale: locale,
                currency: estimate.currency,
              ),
              enabled: !isSubmitting,
              onPressed: () => onSelectMinutes(minutes),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.s12),
        OutlinedButton(
          onPressed: isSubmitting ? null : onCustomDuration,
          child: Text(l10n.clientPostChargeExtensionCustomDurationAction),
        ),
        const SizedBox(height: AppSpacing.s8),
        Text(
          l10n.clientPostChargeExtensionEstimateDisclaimer,
          style: AppTypography.caption,
        ),
      ],
    );
  }
}

class _PostChargeExtensionDurationButton extends StatelessWidget {
  const _PostChargeExtensionDurationButton({
    required this.durationLabel,
    required this.amountLabel,
    required this.enabled,
    required this.onPressed,
  });

  final String durationLabel;
  final String amountLabel;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: enabled ? onPressed : null,
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s12,
          vertical: AppSpacing.s8,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(durationLabel, style: AppTypography.body),
          const SizedBox(height: AppSpacing.s4),
          Text(
            amountLabel,
            style: AppTypography.caption.copyWith(color: AppColors.brand),
          ),
        ],
      ),
    );
  }
}
