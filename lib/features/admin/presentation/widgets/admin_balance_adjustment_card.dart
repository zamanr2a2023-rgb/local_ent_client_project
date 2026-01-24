import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/balance_adjustment.dart';

class AdminBalanceAdjustmentCard extends StatelessWidget {
  const AdminBalanceAdjustmentCard({
    required this.adjustment,
    super.key,
  });

  final BalanceAdjustment adjustment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final currency = NumberFormat.simpleCurrency(locale: locale);
    final formattedDelta = currency.format(adjustment.deltaAmount.abs());
    final timestamp = adjustment.createdAt == null
        ? l10n.adminAuditLogTimestampUnavailable
        : DateFormat.yMMMd(locale).add_Hm().format(adjustment.createdAt!);
    final deltaLabel = adjustment.isCredit
        ? l10n.adminAuditLogCreditLabel
        : l10n.adminAuditLogDebitLabel;
    final deltaColor = adjustment.isCredit
        ? AppColors.brand
        : Theme.of(context).colorScheme.error;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${adjustment.clientId} · $deltaLabel',
                  style: AppTypography.title,
                ),
              ),
              Text(
                (adjustment.isCredit ? '+' : '-') + formattedDelta,
                style: AppTypography.title.copyWith(color: deltaColor),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            adjustment.reason,
            style: AppTypography.body,
          ),
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${l10n.adminAuditLogAdminLabel}: ${adjustment.adminId}',
                  style: AppTypography.bodySmall,
                ),
              ),
              Text(
                timestamp,
                style: AppTypography.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
