import 'package:flutter/material.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';

class ReportContextCard extends StatelessWidget {
  const ReportContextCard({
    required this.title,
    required this.subtitle,
    required this.lines,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.title),
          const SizedBox(height: AppSpacing.s8),
          Text(subtitle, style: AppTypography.bodySmall),
          for (final line in lines) ...[
            const SizedBox(height: AppSpacing.s6),
            Text(line, style: AppTypography.caption),
          ],
        ],
      ),
    );
  }
}

class ReportKpiItem {
  const ReportKpiItem({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

class ReportKpiStrip extends StatelessWidget {
  const ReportKpiStrip({
    required this.items,
    super.key,
  });

  final List<ReportKpiItem> items;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s12,
      runSpacing: AppSpacing.s12,
      children: items
          .map(
            (item) => Container(
              constraints: const BoxConstraints(minWidth: 140),
              padding: const EdgeInsets.all(AppSpacing.s16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.s16),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label,
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  Text(
                    item.value,
                    style: AppTypography.title,
                  ),
                ],
              ),
            ),
          )
          .toList(growable: false),
    );
  }
}

class ReportExportActions extends StatelessWidget {
  const ReportExportActions({
    required this.isExporting,
    required this.onExportCsv,
    required this.onExportXlsx,
    super.key,
  });

  final bool isExporting;
  final VoidCallback? onExportCsv;
  final VoidCallback? onExportXlsx;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s8,
      runSpacing: AppSpacing.s8,
      children: [
        FilledButton.icon(
          onPressed: isExporting ? null : onExportCsv,
          icon: const Icon(Icons.description_outlined),
          label: const Text('Exportar CSV'),
        ),
        OutlinedButton.icon(
          onPressed: isExporting ? null : onExportXlsx,
          icon: const Icon(Icons.table_view_outlined),
          label: const Text('Exportar XLSX'),
        ),
      ],
    );
  }
}
