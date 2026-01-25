import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/audit_action_type.dart';
import '../../domain/entities/audit_entry.dart';

class AdminAuditEntryCard extends StatelessWidget {
  const AdminAuditEntryCard({
    super.key,
    required this.entry,
    required this.onTap,
  });

  final AuditEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final dateLabel = entry.createdAt == null
        ? l10n.adminAuditTimestampUnavailable
        : DateFormat.yMMMd(locale).add_Hm().format(entry.createdAt!);
    final actionLabel = _actionLabel(l10n, entry.actionType);

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(actionLabel, style: AppTypography.title),
                  Text(
                    dateLabel,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                '${l10n.adminAuditAdminLabel}: ${entry.adminName}',
                style: AppTypography.bodySmall,
              ),
              if (entry.subject != null && entry.subject!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s4),
                Text(
                  '${l10n.adminAuditSubjectLabel}: ${entry.subject}',
                  style: AppTypography.bodySmall,
                ),
              ],
              if (entry.reason.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s12),
                Text(
                  entry.reason,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _actionLabel(AppLocalizations l10n, AuditActionType type) {
    switch (type) {
      case AuditActionType.balanceAdjustment:
        return l10n.adminAuditActionBalanceAdjustment;
      case AuditActionType.tariffEdit:
        return l10n.adminAuditActionTariffEdit;
      case AuditActionType.tripSurcharge:
        return l10n.adminAuditActionTripSurcharge;
    }
  }
}
