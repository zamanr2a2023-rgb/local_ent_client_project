import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';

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
    required this.tooltip,
  });

  final String label;
  final String value;
  final String tooltip;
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
              constraints: const BoxConstraints(
                minWidth: 140,
                maxWidth: 220,
              ),
              padding: const EdgeInsets.all(AppSpacing.s16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.s16),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.s6,
                    runSpacing: AppSpacing.s6,
                    children: [
                      Text(
                        item.label,
                        style: AppTypography.caption,
                      ),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () => _showKpiInfoSheet(context, item),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              Icons.info_outline,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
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

  Future<void> _showKpiInfoSheet(
    BuildContext context,
    ReportKpiItem item,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s24,
              AppSpacing.s12,
              AppSpacing.s24,
              AppSpacing.s24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                Text(item.label, style: AppTypography.title),
                const SizedBox(height: AppSpacing.s8),
                Text(item.value, style: AppTypography.headline),
                const SizedBox(height: AppSpacing.s12),
                Text(item.tooltip, style: AppTypography.body),
              ],
            ),
          ),
        );
      },
    );
  }
}

class ReportSectionHeader extends StatelessWidget {
  const ReportSectionHeader({
    required this.title,
    required this.actions,
    super.key,
  });

  final String title;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 720) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.title),
              const SizedBox(height: AppSpacing.s12),
              actions,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(title, style: AppTypography.title),
            ),
            const SizedBox(width: AppSpacing.s12),
            actions,
          ],
        );
      },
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
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: AppSpacing.s8,
      runSpacing: AppSpacing.s8,
      children: [
        FilledButton.icon(
          onPressed: isExporting ? null : onExportCsv,
          icon: const Icon(Icons.description_outlined),
          label: Text(l10n.reportExportCsv),
        ),
        OutlinedButton.icon(
          onPressed: isExporting ? null : onExportXlsx,
          icon: const Icon(Icons.table_view_outlined),
          label: Text(l10n.reportExportXlsx),
        ),
      ],
    );
  }
}

class ReportHorizontalTableViewport extends StatelessWidget {
  const ReportHorizontalTableViewport({
    required this.scrollKey,
    required this.minTableWidth,
    required this.child,
    super.key,
  });

  final Key scrollKey;
  final double minTableWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final hasBoundedWidth =
            constraints.hasBoundedWidth && constraints.maxWidth.isFinite;
        final viewportWidth = hasBoundedWidth
            ? constraints.maxWidth
            : minTableWidth;
        final tableWidth = viewportWidth > minTableWidth
            ? viewportWidth
            : minTableWidth;

        if (!hasBoundedWidth) {
          developer.log(
            'Viewport sem largura finita; a usar largura mínima de fallback.',
            name: 'ReportHorizontalTableViewport',
            error: {'minTableWidth': minTableWidth},
          );
        }

        return SingleChildScrollView(
          // Do not use PageStorageKey here. PaginatedDataTable persists an int
          // firstRowIndex in PageStorage; the horizontal scroll view would
          // otherwise persist a double offset in the same ancestry chain.
          key: ValueKey<Key>(scrollKey),
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: tableWidth,
            child: child,
          ),
        );
      },
    );
  }
}
