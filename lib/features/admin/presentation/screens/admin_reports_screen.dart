import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/ui/components/list_filters/filter_bar.dart';
import '../../../../app/ui/components/list_filters/filter_results_empty_state.dart';
import '../../../../app/ui/components/list_filters/filters_bottom_sheet.dart';
import '../../../../app/ui/components/scrollable_page_body.dart';
import '../../../../core/domain/entities/sort_order.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../reports/domain/entities/report_debt_filter.dart';
import '../../../reports/domain/entities/report_query.dart';
import '../../../reports/domain/entities/report_result.dart';
import '../../../reports/domain/entities/report_row.dart';
import '../../../reports/domain/entities/report_sort.dart';
import '../../../reports/domain/entities/report_type.dart';
import '../../../reports/domain/entities/share_anchor_bounds.dart';
import '../../../reports/presentation/providers/reports_export_controller.dart';
import '../../../reports/presentation/providers/reports_filter_controller.dart';
import '../../../reports/presentation/providers/reports_filter_query_mapper.dart';
import '../../../reports/presentation/providers/reports_filter_state.dart';
import '../../../reports/presentation/providers/reports_results_provider.dart';

class AdminReportsScreen extends ConsumerStatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  ConsumerState<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends ConsumerState<AdminReportsScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filter = ref.watch(reportsFilterProvider);
    final reportAsync = ref.watch(reportsResultsProvider);
    final exportState = ref.watch(reportsExportControllerProvider);
    final hasRows = reportAsync.valueOrNull?.rows.isNotEmpty ?? false;

    ref.listen(reportsExportControllerProvider, (previous, next) {
      if (previous?.fallbackCsv != next.fallbackCsv &&
          next.fallbackCsv != null) {
        unawaited(_showExportDialog(context, next.fallbackCsv!));
      }
      if (previous?.hasError != next.hasError && next.hasError == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.adminReportsExportError)),
        );
        ref.read(reportsExportControllerProvider.notifier).clear();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.adminReportsTitle),
        actions: [
          SettingsActionButton(tooltip: l10n.settingsAction),
        ],
      ),
      body: SafeArea(
        child: ScrollablePageBody(
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.adminReportsHeadline,
                style: AppTypography.headline,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                l10n.adminReportsDescription,
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.s24),
              _ReportsTopFiltersBar(
                filter: filter,
                onTypeChanged: (type) {
                  ref.read(reportsFilterProvider.notifier).updateType(type);
                },
                onSortPresetChanged: (preset) {
                  ref
                      .read(reportsFilterProvider.notifier)
                      .updateSortBy(
                        preset.sortBy,
                      );
                  ref
                      .read(reportsFilterProvider.notifier)
                      .updateSortOrder(
                        preset.sortOrder,
                      );
                },
                onResetFilters: () =>
                    ref.read(reportsFilterProvider.notifier).clearFilters(),
                onOpenAdvancedFilters: () {
                  _openAdvancedFiltersSheet(context, filter);
                },
              ),
              const SizedBox(height: AppSpacing.s24),
              LayoutBuilder(
                builder: (context, constraints) {
                  final exportButton = _buildExportButton(
                    context,
                    filter,
                    exportState,
                    hasRows: hasRows,
                  );

                  if (constraints.maxWidth < 360) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.adminReportsResultsTitle,
                          style: AppTypography.title,
                        ),
                        const SizedBox(height: AppSpacing.s8),
                        exportButton,
                      ],
                    );
                  }

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        l10n.adminReportsResultsTitle,
                        style: AppTypography.title,
                      ),
                      exportButton,
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.s12),
            ],
          ),
          contentSlivers: _buildReportSlivers(
            context,
            l10n,
            reportAsync,
            filter,
            onResetFilters: () =>
                ref.read(reportsFilterProvider.notifier).clearFilters(),
            onAdjustFilters: () => _openAdvancedFiltersSheet(context, filter),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildReportSlivers(
    BuildContext context,
    AppLocalizations l10n,
    AsyncValue<ReportResult> reportAsync,
    ReportsFilterState filter, {
    required VoidCallback onResetFilters,
    required VoidCallback onAdjustFilters,
  }) {
    return reportAsync.when(
      data: (report) {
        if (report.rows.isEmpty) {
          return <Widget>[
            _buildStateSliver(
              filter.hasActiveFilters
                  ? FilterResultsEmptyState(
                      onResetFilters: onResetFilters,
                      onAdjustFilters: onAdjustFilters,
                    )
                  : _EmptyState(
                      title: l10n.adminReportsEmptyTitle,
                      description: l10n.adminReportsEmptyDescription,
                    ),
            ),
          ];
        }
        return <Widget>[
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
            sliver: SliverToBoxAdapter(
              child: _ReportsTable(
                rows: report.rows,
                reportType: filter.type,
              ),
            ),
          ),
        ];
      },
      loading: () => <Widget>[
        _buildStateSliver(
          _LoadingState(
            message: l10n.adminReportsLoadingMessage,
          ),
        ),
      ],
      error: (error, stackTrace) {
        developer.log(
          'Falha ao carregar relatório.',
          name: 'AdminReportsScreen',
          error: error,
          stackTrace: stackTrace,
        );
        return <Widget>[
          _buildStateSliver(
            _ErrorState(
              title: l10n.adminReportsErrorTitle,
              actionLabel: l10n.adminReportsErrorAction,
              onRetry: () => ref.invalidate(reportsResultsProvider),
            ),
          ),
        ];
      },
    );
  }

  Widget _buildStateSliver(Widget child) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
        child: child,
      ),
    );
  }

  Future<void> _pickDateRange(
    BuildContext context,
    ReportsFilterState filter,
  ) async {
    developer.log(
      'A abrir seletor de datas para relatórios.',
      name: 'AdminReportsScreen',
    );
    final l10n = AppLocalizations.of(context);
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023, 1, 1),
      lastDate: DateTime.now(),
      initialDateRange: filter.dateRange,
      helpText: l10n.adminReportsDateRangeLabel,
      confirmText: l10n.adminReportsDateRangeConfirm,
      cancelText: l10n.adminReportsDateRangeCancel,
    );
    if (range != null && mounted) {
      ref.read(reportsFilterProvider.notifier).updateDateRange(range);
    }
  }

  Future<void> _openAdvancedFiltersSheet(
    BuildContext context,
    ReportsFilterState filter,
  ) {
    return FiltersBottomSheet.show(
      context: context,
      title: AppLocalizations.of(context).listFiltersMoreAction,
      child: _ReportsFiltersCard(
        filter: filter,
        onTypeChanged: (type) =>
            ref.read(reportsFilterProvider.notifier).updateType(type),
        onDateRangeTap: () => _pickDateRange(context, filter),
        onDebtFilterChanged: (debtFilter) => ref
            .read(reportsFilterProvider.notifier)
            .updateDebtFilter(
              debtFilter,
            ),
        onDriverSearchChanged: (value) => ref
            .read(reportsFilterProvider.notifier)
            .updateDriverSearchText(
              value,
            ),
        onVehicleSearchChanged: (value) => ref
            .read(reportsFilterProvider.notifier)
            .updateVehicleSearchText(
              value,
            ),
      ),
      onClear: () {
        ref.read(reportsFilterProvider.notifier).clearFilters();
        Navigator.of(context).pop();
      },
      onApply: () {
        Navigator.of(context).pop();
      },
    );
  }

  Future<void> _exportCsv(
    BuildContext context,
    ReportsFilterState filter,
  ) async {
    developer.log(
      'A exportar relatório ${filter.type}.',
      name: 'AdminReportsScreen',
    );
    final locale = Localizations.localeOf(context).toString();
    final l10n = AppLocalizations.of(context);
    unawaited(
      ref
          .read(reportsExportControllerProvider.notifier)
          .export(
            _buildQuery(filter),
            locale: locale,
            shareAnchorBounds: _buildShareAnchorBounds(context),
            shareSubject: l10n.adminReportsTitle,
          ),
    );
  }

  ReportQuery _buildQuery(ReportsFilterState filter) {
    return buildReportQueryFromFilter(filter);
  }

  Future<void> _showExportDialog(BuildContext context, String csv) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final didCopy = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.adminReportsExportDialogTitle),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: SelectableText(csv),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.adminReportsExportDismissAction),
            ),
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: csv));
                if (!context.mounted) {
                  return;
                }
                Navigator.of(context).pop(true);
              },
              child: Text(l10n.adminReportsExportCopyAction),
            ),
          ],
        );
      },
    );
    if (!mounted) {
      return;
    }
    ref.read(reportsExportControllerProvider.notifier).clear();
    if (didCopy ?? false) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.adminReportsExportCopiedMessage)),
      );
    }
  }

  Widget _buildExportButton(
    BuildContext context,
    ReportsFilterState filter,
    ReportsExportState exportState, {
    required bool hasRows,
  }) {
    final l10n = AppLocalizations.of(context);
    return Builder(
      builder: (buttonContext) {
        return TextButton.icon(
          onPressed: exportState.isLoading || !hasRows
              ? null
              : () => _exportCsv(buttonContext, filter),
          icon: exportState.isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.download),
          label: Text(l10n.adminReportsExportAction),
        );
      },
    );
  }

  ShareAnchorBounds? _buildShareAnchorBounds(BuildContext context) {
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return null;
    }
    final topLeft = renderObject.localToGlobal(Offset.zero);
    return ShareAnchorBounds(
      left: topLeft.dx,
      top: topLeft.dy,
      width: renderObject.size.width,
      height: renderObject.size.height,
    );
  }
}

class _ReportsSortPreset {
  const _ReportsSortPreset({
    required this.id,
    required this.label,
    required this.sortBy,
    required this.sortOrder,
  });

  final String id;
  final String label;
  final ReportSortBy sortBy;
  final SortOrder sortOrder;
}

class _ReportsTopFiltersBar extends StatelessWidget {
  const _ReportsTopFiltersBar({
    required this.filter,
    required this.onTypeChanged,
    required this.onSortPresetChanged,
    required this.onResetFilters,
    required this.onOpenAdvancedFilters,
  });

  final ReportsFilterState filter;
  final ValueChanged<ReportType> onTypeChanged;
  final ValueChanged<_ReportsSortPreset> onSortPresetChanged;
  final VoidCallback onResetFilters;
  final VoidCallback onOpenAdvancedFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final presets = _buildPresets(l10n);
    final currentPreset = _resolvePreset(filter, presets);
    return FilterBar<String>(
      quickChips: <FilterBarChipOption<Object>>[
        FilterBarChipOption<Object>(
          value: ReportType.client.name,
          label: l10n.adminReportsTypeClient,
          isSelected: filter.type == ReportType.client,
        ),
        FilterBarChipOption<Object>(
          value: ReportType.driver.name,
          label: l10n.adminReportsTypeDriver,
          isSelected: filter.type == ReportType.driver,
        ),
        FilterBarChipOption<Object>(
          value: ReportType.vehicle.name,
          label: l10n.adminReportsTypeVehicle,
          isSelected: filter.type == ReportType.vehicle,
        ),
        FilterBarChipOption<Object>(
          value: ReportType.period.name,
          label: l10n.adminReportsTypePeriod,
          isSelected: filter.type == ReportType.period,
        ),
      ],
      selectedSort: currentPreset.id,
      sortOptions: presets
          .map(
            (preset) => FilterBarSortOption<String>(
              value: preset.id,
              label: preset.label,
            ),
          )
          .toList(growable: false),
      onChipSelected: (value) {
        final type = ReportType.values.firstWhere(
          (item) => item.name == value.toString(),
          orElse: () => ReportType.client,
        );
        onTypeChanged(type);
      },
      onSortSelected: (value) {
        final preset = presets.firstWhere(
          (item) => item.id == value,
          orElse: () => presets.first,
        );
        onSortPresetChanged(preset);
      },
      hasActiveFilters: filter.hasActiveFilters,
      onResetFilters: onResetFilters,
      onMoreFiltersPressed: onOpenAdvancedFilters,
    );
  }

  List<_ReportsSortPreset> _buildPresets(AppLocalizations l10n) {
    return <_ReportsSortPreset>[
      _ReportsSortPreset(
        id: 'cost_desc',
        label: l10n.adminReportsSortHighestCost,
        sortBy: ReportSortBy.totalCost,
        sortOrder: SortOrder.descending,
      ),
      _ReportsSortPreset(
        id: 'trip_count_desc',
        label: l10n.adminReportsSortMostTrips,
        sortBy: ReportSortBy.tripCount,
        sortOrder: SortOrder.descending,
      ),
      _ReportsSortPreset(
        id: 'duration_desc',
        label: l10n.adminReportsSortLongestDuration,
        sortBy: ReportSortBy.totalDuration,
        sortOrder: SortOrder.descending,
      ),
      _ReportsSortPreset(
        id: 'label_asc',
        label: l10n.adminReportsSortAlphabetical,
        sortBy: ReportSortBy.label,
        sortOrder: SortOrder.ascending,
      ),
    ];
  }

  _ReportsSortPreset _resolvePreset(
    ReportsFilterState state,
    List<_ReportsSortPreset> presets,
  ) {
    for (final preset in presets) {
      if (preset.sortBy == state.sortBy &&
          preset.sortOrder == state.sortOrder) {
        return preset;
      }
    }
    return presets.first;
  }
}

class _ReportsFiltersCard extends StatelessWidget {
  const _ReportsFiltersCard({
    required this.filter,
    required this.onTypeChanged,
    required this.onDateRangeTap,
    required this.onDebtFilterChanged,
    required this.onDriverSearchChanged,
    required this.onVehicleSearchChanged,
  });

  final ReportsFilterState filter;
  final ValueChanged<ReportType> onTypeChanged;
  final VoidCallback onDateRangeTap;
  final ValueChanged<ReportDebtFilter> onDebtFilterChanged;
  final ValueChanged<String> onDriverSearchChanged;
  final ValueChanged<String> onVehicleSearchChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final dateFormat = DateFormat.yMMMd(locale);
    final dateLabel =
        '${dateFormat.format(filter.dateRange.start)} — '
        '${dateFormat.format(filter.dateRange.end)}';
    final showDriverFilter = shouldShowDriverFilter(filter.type);
    final showVehicleFilter = shouldShowVehicleFilter(filter.type);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.adminReportsFiltersTitle,
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.s12),
          Wrap(
            spacing: AppSpacing.s16,
            runSpacing: AppSpacing.s16,
            children: [
              SizedBox(
                width: 240,
                child: DropdownButtonFormField<ReportType>(
                  initialValue: filter.type,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.adminReportsTypeLabel,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: ReportType.client,
                      child: Text(
                        l10n.adminReportsTypeClient,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem(
                      value: ReportType.driver,
                      child: Text(
                        l10n.adminReportsTypeDriver,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem(
                      value: ReportType.vehicle,
                      child: Text(
                        l10n.adminReportsTypeVehicle,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem(
                      value: ReportType.period,
                      child: Text(
                        l10n.adminReportsTypePeriod,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      onTypeChanged(value);
                    }
                  },
                ),
              ),
              SizedBox(
                width: 240,
                child: DropdownButtonFormField<ReportDebtFilter>(
                  initialValue: filter.debtFilter,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.adminReportsDebtFilterLabel,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: ReportDebtFilter.all,
                      child: Text(
                        l10n.adminReportsDebtFilterAll,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem(
                      value: ReportDebtFilter.withDebt,
                      child: Text(
                        l10n.adminReportsDebtFilterWithDebt,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem(
                      value: ReportDebtFilter.withoutDebt,
                      child: Text(
                        l10n.adminReportsDebtFilterWithoutDebt,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      onDebtFilterChanged(value);
                    }
                  },
                ),
              ),
              SizedBox(
                width: 280,
                child: OutlinedButton(
                  onPressed: onDateRangeTap,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.adminReportsDateRangeLabel,
                        style: AppTypography.caption,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        dateLabel,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (showDriverFilter)
                SizedBox(
                  width: 280,
                  child: TextFormField(
                    initialValue: filter.driverSearchText,
                    decoration: InputDecoration(
                      labelText: l10n.adminReportsDriverSearchLabel,
                      hintText: l10n.adminReportsDriverSearchHint,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: onDriverSearchChanged,
                  ),
                ),
              if (showVehicleFilter)
                SizedBox(
                  width: 280,
                  child: TextFormField(
                    initialValue: filter.vehicleSearchText,
                    decoration: InputDecoration(
                      labelText: l10n.adminReportsVehicleSearchLabel,
                      hintText: l10n.adminReportsVehicleSearchHint,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: onVehicleSearchChanged,
                  ),
                ),
            ],
          ),
          if (!showDriverFilter || !showVehicleFilter) ...[
            const SizedBox(height: AppSpacing.s8),
            Text(
              l10n.adminReportsContextualFiltersHint,
              style: AppTypography.caption,
            ),
          ],
        ],
      ),
    );
  }
}

class _ReportsTable extends StatelessWidget {
  const _ReportsTable({
    required this.rows,
    required this.reportType,
  });

  final List<ReportRow> rows;
  final ReportType reportType;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final moneyFormatter = euroCurrencyFormatter;
    final distanceFormat = NumberFormat('#0.0', locale);
    final intFormat = NumberFormat.decimalPattern(locale);
    final dateFormat = DateFormat.yMMMd(locale);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: AppSpacing.s24,
            columns: [
              DataColumn(label: Text(_labelHeader(reportType, l10n))),
              DataColumn(label: Text(l10n.adminReportsColumnTrips)),
              DataColumn(label: Text(l10n.adminReportsColumnDuration)),
              DataColumn(label: Text(l10n.adminReportsColumnDistance)),
              DataColumn(label: Text(l10n.adminReportsColumnCost)),
              DataColumn(label: Text(l10n.adminReportsColumnDebt)),
            ],
            rows: rows
                .map(
                  (row) => DataRow(
                    cells: [
                      DataCell(
                        Text(
                          _rowLabel(row, reportType, dateFormat),
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      DataCell(Text(intFormat.format(row.metrics.tripCount))),
                      DataCell(
                        Text(_formatDuration(row.metrics.totalDuration)),
                      ),
                      DataCell(
                        Text(
                          distanceFormat.format(row.metrics.totalDistanceKm),
                        ),
                      ),
                      DataCell(
                        Text(
                          _formatEurMinor(
                            moneyFormatter: moneyFormatter,
                            locale: locale,
                            value: row.metrics.totalCostMinor,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          _formatEurMinor(
                            moneyFormatter: moneyFormatter,
                            locale: locale,
                            value: row.metrics.totalDebtMinor,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }

  String _labelHeader(ReportType type, AppLocalizations l10n) {
    switch (type) {
      case ReportType.client:
        return l10n.adminReportsColumnClient;
      case ReportType.driver:
        return l10n.adminReportsColumnDriver;
      case ReportType.vehicle:
        return l10n.adminReportsColumnVehicle;
      case ReportType.period:
        return l10n.adminReportsColumnPeriod;
    }
  }

  String _rowLabel(ReportRow row, ReportType type, DateFormat dateFormat) {
    if (type == ReportType.period && row.periodStart != null) {
      return dateFormat.format(row.periodStart!);
    }
    return row.label;
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
    }
    return '${minutes}m';
  }

  String _formatEurMinor({
    required CurrencyFormatter moneyFormatter,
    required String locale,
    required int value,
  }) {
    return moneyFormatter.formatMinor(
      value,
      locale: locale,
      sourceCurrency: CurrencyCode.eur,
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: AppSpacing.s12),
          Text(message, style: AppTypography.bodySmall),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: AppTypography.title),
          const SizedBox(height: AppSpacing.s8),
          Text(description, style: AppTypography.bodySmall),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.title,
    required this.actionLabel,
    required this.onRetry,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: AppTypography.title),
          const SizedBox(height: AppSpacing.s12),
          OutlinedButton(
            onPressed: onRetry,
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
