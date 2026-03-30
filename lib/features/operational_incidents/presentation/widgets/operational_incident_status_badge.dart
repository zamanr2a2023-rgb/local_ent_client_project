import 'package:flutter/material.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/operational_monitoring_enums.dart';

class OperationalIncidentStatusBadge extends StatelessWidget {
  const OperationalIncidentStatusBadge({required this.status, super.key});

  final OperationalIncidentStatus status;

  @override
  Widget build(BuildContext context) {
    final color = _colorForStatus(status);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.s8),
      ),
      child: Text(
        _labelForStatus(AppLocalizations.of(context), status),
        style: AppTypography.bodySmall.copyWith(color: color),
      ),
    );
  }

  Color _colorForStatus(OperationalIncidentStatus value) {
    switch (value) {
      case OperationalIncidentStatus.open:
        return AppColors.error;
      case OperationalIncidentStatus.acknowledged:
        return AppColors.warning;
      case OperationalIncidentStatus.approved:
        return AppColors.brand;
      case OperationalIncidentStatus.dismissed:
        return AppColors.textTertiary;
      case OperationalIncidentStatus.confirmed:
        return AppColors.success;
    }
  }

  String _labelForStatus(
    AppLocalizations l10n,
    OperationalIncidentStatus value,
  ) {
    switch (value) {
      case OperationalIncidentStatus.open:
        return l10n.operationalIncidentStatusOpen;
      case OperationalIncidentStatus.acknowledged:
        return l10n.operationalIncidentStatusAcknowledged;
      case OperationalIncidentStatus.approved:
        return l10n.operationalIncidentStatusApproved;
      case OperationalIncidentStatus.dismissed:
        return l10n.operationalIncidentStatusDismissed;
      case OperationalIncidentStatus.confirmed:
        return l10n.operationalIncidentStatusConfirmed;
    }
  }
}
