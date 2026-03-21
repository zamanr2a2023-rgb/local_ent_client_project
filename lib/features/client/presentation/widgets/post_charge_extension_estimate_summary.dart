import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../formatters/post_charge_extension_duration_label_formatter.dart';

class PostChargeExtensionEstimateSummary extends StatelessWidget {
  const PostChargeExtensionEstimateSummary({
    super.key,
    required this.requestedMinutes,
    required this.estimatedCharge,
    required this.locale,
    required this.moneyFormatter,
  });

  final int requestedMinutes;
  final Money estimatedCharge;
  final String locale;
  final CurrencyFormatter moneyFormatter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final durationLabel = formatPostChargeExtensionDurationLabel(
      l10n,
      requestedMinutes,
    );
    final amountLabel = moneyFormatter.formatMoney(
      estimatedCharge,
      locale: locale,
      currency: estimatedCharge.currency,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.clientPostChargeExtensionEstimateForDuration(
            durationLabel,
            amountLabel,
          ),
          style: AppTypography.bodySmall,
        ),
        const SizedBox(height: AppSpacing.s4),
        Text(
          l10n.clientPostChargeExtensionEstimateDisclaimer,
          style: AppTypography.caption,
        ),
      ],
    );
  }
}
