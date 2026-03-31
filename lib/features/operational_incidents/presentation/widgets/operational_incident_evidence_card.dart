import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/operational_distance_evidence.dart';

class OperationalIncidentEvidenceCard extends StatelessWidget {
  const OperationalIncidentEvidenceCard({
    required this.title,
    required this.evidence,
    super.key,
  });

  final String title;
  final OperationalDistanceEvidence evidence;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final formatter = NumberFormat('#,##0.0#', locale);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: AppTypography.title),
          const SizedBox(height: AppSpacing.s12),
          _EvidenceRow(
            label: l10n.operationalIncidentExpectedKmLabel,
            value: _formatKm(
              formatter,
              evidence.expectedKm,
              fallbackLabel: l10n.operationalIncidentNoDataLabel,
            ),
          ),
          _EvidenceRow(
            label: l10n.operationalIncidentActualKmLabel,
            value: _formatKm(
              formatter,
              evidence.actualKm,
              fallbackLabel: l10n.operationalIncidentNoDataLabel,
            ),
          ),
          _EvidenceRow(
            label: l10n.operationalIncidentExtraKmLabel,
            value: _formatKm(
              formatter,
              evidence.varianceKm,
              fallbackLabel: l10n.operationalIncidentNoDataLabel,
            ),
            emphasis: evidence.varianceKm != null && evidence.varianceKm! > 0,
          ),
          _EvidenceRow(
            label: l10n.operationalIncidentVariancePctLabel,
            value: _formatPercent(
              formatter,
              evidence.variancePct,
              fallbackLabel: l10n.operationalIncidentNoDataLabel,
            ),
          ),
        ],
      ),
    );
  }

  String _formatKm(
    NumberFormat formatter,
    double? value, {
    required String fallbackLabel,
  }) {
    if (value == null) {
      return fallbackLabel;
    }
    return '${formatter.format(value)} km';
  }

  String _formatPercent(
    NumberFormat formatter,
    double? value, {
    required String fallbackLabel,
  }) {
    if (value == null) {
      return fallbackLabel;
    }
    return '${formatter.format(value)}%';
  }
}

class _EvidenceRow extends StatelessWidget {
  const _EvidenceRow({
    required this.label,
    required this.value,
    this.emphasis = false,
  });

  final String label;
  final String value;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final valueStyle = emphasis
        ? AppTypography.bodySmall.copyWith(
            color: AppColors.error,
            fontWeight: FontWeight.w600,
          )
        : AppTypography.bodySmall;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: AppTypography.bodySmall)),
          Text(value, style: valueStyle),
        ],
      ),
    );
  }
}
