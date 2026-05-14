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
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s8),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTypography.title)),
              const SizedBox(width: AppSpacing.s8),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.brandContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.s8),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s8,
                    vertical: AppSpacing.s4,
                  ),
                  child: Text(
                    subtitle,
                    style: AppTypography.label.copyWith(
                      color: AppColors.onBrandContainer,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final line in lines) ...[
                  _ReportContextPill(line: line),
                  const SizedBox(width: AppSpacing.s8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportContextPill extends StatelessWidget {
  const _ReportContextPill({required this.line});

  final String line;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.s8),
        border: Border.all(color: AppColors.divider),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s6,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Text(
            line,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption,
          ),
        ),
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final columnCount = constraints.maxWidth >= 980
            ? 4
            : constraints.maxWidth >= 640
            ? 3
            : 2;
        final spacing = AppSpacing.s8;
        final tileWidth =
            (constraints.maxWidth - (spacing * (columnCount - 1))) /
            columnCount;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items
              .map(
                (item) => SizedBox(
                  width: tileWidth,
                  child: _ReportKpiTile(
                    item: item,
                    onTap: () => _showKpiInfoSheet(context, item),
                  ),
                ),
              )
              .toList(growable: false),
        );
      },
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

class _ReportKpiTile extends StatelessWidget {
  const _ReportKpiTile({
    required this.item,
    required this.onTap,
  });

  final ReportKpiItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s8),
        side: const BorderSide(color: AppColors.divider),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.s8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption,
                    ),
                  ),
                  Icon(
                    Icons.info_outline,
                    size: 15,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(
                item.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.title,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ReportSectionHeader extends StatelessWidget {
  const ReportSectionHeader({
    required this.title,
    this.actions,
    super.key,
  });

  final String title;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 720) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.title),
              if (actions != null) ...[
                const SizedBox(height: AppSpacing.s12),
                actions!,
              ],
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(title, style: AppTypography.title),
            ),
            if (actions != null) ...[
              const SizedBox(width: AppSpacing.s12),
              actions!,
            ],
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

class ReportPreparedExportPanel extends StatelessWidget {
  const ReportPreparedExportPanel({
    required this.description,
    required this.isDatasetComplete,
    required this.isExporting,
    required this.onExportCsv,
    required this.onExportXlsx,
    super.key,
  });

  final String description;
  final bool isDatasetComplete;
  final bool isExporting;
  final VoidCallback? onExportCsv;
  final VoidCallback? onExportXlsx;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: isDatasetComplete
            ? AppColors.brandContainer
            : AppColors.warning.withAlpha(24),
        borderRadius: BorderRadius.circular(AppSpacing.s8),
        border: Border.all(
          color: isDatasetComplete
              ? AppColors.brandContainer
              : AppColors.warning,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final actions = ReportExportActions(
            isExporting: isExporting || !isDatasetComplete,
            onExportCsv: onExportCsv,
            onExportXlsx: onExportXlsx,
          );
          final copy = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Exportação preparada',
                style: AppTypography.title.copyWith(
                  color: isDatasetComplete
                      ? AppColors.onBrandContainer
                      : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(
                isDatasetComplete
                    ? description
                    : 'Refine os filtros para materializar o dataset antes de exportar.',
                style: AppTypography.bodySmall.copyWith(
                  color: isDatasetComplete
                      ? AppColors.onBrandContainer
                      : AppColors.textSecondary,
                ),
              ),
            ],
          );
          if (constraints.maxWidth < 720) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                copy,
                const SizedBox(height: AppSpacing.s12),
                actions,
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: copy),
              const SizedBox(width: AppSpacing.s12),
              actions,
            ],
          );
        },
      ),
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
