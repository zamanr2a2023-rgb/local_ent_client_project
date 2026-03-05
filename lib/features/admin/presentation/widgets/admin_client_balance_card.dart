import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/client_balance_summary.dart';

class AdminClientBalanceCard extends StatelessWidget {
  const AdminClientBalanceCard({
    required this.summary,
    required this.onAdjust,
    super.key,
  });

  final ClientBalanceSummary summary;
  final VoidCallback onAdjust;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final formattedBalance = euroCurrencyFormatter.formatMoney(
      summary.balance,
      locale: locale,
    );
    final formattedLimit = euroCurrencyFormatter.formatMoney(
      summary.debtLimit,
      locale: locale,
    );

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
          Text(
            summary.profile.name.isNotEmpty
                ? summary.profile.name
                : l10n.adminBalancesAnonymousClient,
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            summary.profile.phone.isNotEmpty
                ? summary.profile.phone
                : summary.profile.email,
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: [
              Expanded(
                child: _BalanceValue(
                  label: l10n.adminBalancesCurrentBalance,
                  value: formattedBalance,
                  highlight: summary.isOverDebtLimit
                      ? Theme.of(context).colorScheme.error
                      : AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: _BalanceValue(
                  label: l10n.adminBalancesDebtLimit,
                  value: formattedLimit,
                  highlight: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onAdjust,
              child: Text(l10n.adminBalancesAdjustAction),
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceValue extends StatelessWidget {
  const _BalanceValue({
    required this.label,
    required this.value,
    required this.highlight,
  });

  final String label;
  final String value;
  final Color highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.caption),
        const SizedBox(height: AppSpacing.s4),
        Text(
          value,
          style: AppTypography.title.copyWith(color: highlight),
        ),
      ],
    );
  }
}
