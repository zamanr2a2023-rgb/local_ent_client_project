import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/ui/components/technical_details/technical_details_section.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/audit_action_type.dart';
import '../../domain/entities/audit_entry.dart';
import '../formatters/admin_audit_subject_presenter.dart';
import '../formatters/admin_audit_value_formatter.dart';

class AdminAuditDetailScreen extends StatelessWidget {
  const AdminAuditDetailScreen({
    super.key,
    required this.entry,
  });

  final AuditEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final formatter = AdminAuditValueFormatter(l10n: l10n, locale: locale);
    final subjectPresenter = AdminAuditSubjectPresenter(l10n: l10n);
    final changes = formatter.buildChanges(entry);
    final subjectLabel = subjectPresenter.present(entry);
    final dateLabel = entry.createdAt == null
        ? l10n.adminAuditTimestampUnavailable
        : DateFormat.yMMMd(locale).add_Hm().format(entry.createdAt!);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.adminAuditDetailTitle),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _actionLabel(l10n, entry.actionType),
                style: AppTypography.headline,
              ),
              const SizedBox(height: AppSpacing.s16),
              _SectionCard(
                title: l10n.adminAuditDetailSectionAction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DetailRow(
                      label: l10n.adminAuditDetailAdminLabel,
                      value: entry.adminIdentity,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    _DetailRow(
                      label: l10n.adminAuditDetailDateLabel,
                      value: dateLabel,
                    ),
                    if (subjectLabel != null &&
                        subjectLabel.trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.s8),
                      _DetailRow(
                        label: l10n.adminAuditDetailSubjectLabel,
                        value: subjectLabel,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              _SectionCard(
                title: l10n.adminAuditDetailSectionReason,
                child: Text(
                  entry.reason.isEmpty
                      ? l10n.adminAuditDetailReasonUnavailable
                      : entry.reason,
                  style: AppTypography.bodySmall,
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              _SectionCard(
                title: l10n.adminAuditDetailSectionValues,
                child: changes.isEmpty
                    ? Text(
                        l10n.adminAuditDetailNoValues,
                        style: AppTypography.bodySmall,
                      )
                    : _AuditValuesTable(
                        changes: changes,
                      ),
              ),
              const SizedBox(height: AppSpacing.s16),
              TechnicalDetailsSection(
                title: l10n.technicalDetailsTitle,
                copyTooltip: l10n.technicalDetailsCopyTooltip,
                copiedMessage: l10n.technicalDetailsCopiedMessage,
                items: <TechnicalDetailItem>[
                  TechnicalDetailItem(
                    label: l10n.technicalDetailsAuditEntryIdLabel,
                    value: entry.id,
                  ),
                  TechnicalDetailItem(
                    label: l10n.technicalDetailsAdminIdLabel,
                    value: entry.adminId,
                  ),
                  TechnicalDetailItem(
                    label: l10n.technicalDetailsAuditSubjectRawLabel,
                    value: entry.subject ?? '',
                  ),
                ],
              ),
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

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.title),
          const SizedBox(height: AppSpacing.s12),
          child,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 140,
          child: Text(
            label,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(value, style: AppTypography.bodySmall),
        ),
      ],
    );
  }
}

class _AuditValuesTable extends StatelessWidget {
  const _AuditValuesTable({
    required this.changes,
  });

  final List<AuditValueChange> changes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: AppSpacing.s24,
        columns: [
          DataColumn(label: Text(l10n.adminAuditDetailFieldLabel)),
          DataColumn(label: Text(l10n.adminAuditDetailBeforeLabel)),
          DataColumn(label: Text(l10n.adminAuditDetailAfterLabel)),
        ],
        rows: changes
            .map(
              (change) => DataRow(
                cells: [
                  DataCell(Text(change.label)),
                  DataCell(Text(change.beforeValue)),
                  DataCell(Text(change.afterValue)),
                ],
              ),
            )
            .toList(),
      ),
    );
  }
}
