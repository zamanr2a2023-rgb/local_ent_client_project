import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../../app/presentation/navigation/app_routes.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../../../../app/ui/components/list_filters/filter_bar.dart';
import '../../../../../app/ui/components/list_filters/filter_results_empty_state.dart';
import '../../../../../app/ui/components/list_filters/filters_bottom_sheet.dart';
import '../../../../../core/domain/entities/share_anchor_bounds.dart';
import '../../../../../core/domain/value_objects/money.dart';
import '../../../../../core/services/currency_formatter.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../manager/presentation/mappers/manager_trip_status_presenter.dart';
import '../../../../reports/application/providers/reports_domain_providers.dart';
import '../../../../reports/domain/entities/report_csv_share_outcome.dart';
import '../../../../reports/domain/entities/report_debt_filter.dart';
import '../../../../reports/domain/entities/report_relationship_scope.dart';
import '../../../../reports/domain/entities/trip_explorer_record.dart';
import '../../../../reports/domain/entities/trip_explorer_relationships.dart';
import '../../../../reports/presentation/providers/trip_explorer_controller.dart';
import '../../../../trips/domain/entities/trip_state.dart';

import 'reports_pagination_footer.dart';

class AdminTripExplorerTab extends ConsumerStatefulWidget {
  const AdminTripExplorerTab({super.key});

  @override
  ConsumerState<AdminTripExplorerTab> createState() =>
      _AdminTripExplorerTabState();
}

class _AdminTripExplorerTabState extends ConsumerState<AdminTripExplorerTab> {
  static const ManagerTripStatusPresenter _statusPresenter =
      ManagerTripStatusPresenter();

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(
      () => ref.read(tripExplorerControllerProvider.notifier).initialize(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(tripExplorerControllerProvider);
    final controller = ref.read(tripExplorerControllerProvider.notifier);

    return ListView(
      key: const PageStorageKey<String>('admin-trip-explorer-tab'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s24,
        AppSpacing.s12,
        AppSpacing.s24,
        AppSpacing.s24,
      ),
      children: [
        _ExplorerTopFiltersBar(
          state: state,
          onSearchChanged: controller.updateSearchText,
          onDebtChipSelected: (value) {
            final nextDebtFilter = switch (value) {
              'withDebt' => ReportDebtFilter.withDebt,
              'withoutDebt' => ReportDebtFilter.withoutDebt,
              _ => ReportDebtFilter.all,
            };
            unawaited(
              controller.applyStructuredFilters(
                dateRange: state.dateRange,
                clientFilterText: state.clientFilterText,
                driverFilterText: state.driverFilterText,
                vehicleFilterText: state.vehicleFilterText,
                debtFilter: nextDebtFilter,
                tripStatus: state.tripStatus,
                clearTripStatus: state.tripStatus == null,
              ),
            );
          },
          onResetFilters: controller.resetFilters,
          onOpenAdvancedFilters: () =>
              _openAdvancedFiltersSheet(context, state),
        ),
        const SizedBox(height: AppSpacing.s24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                l10n.adminReportsTripExplorerResultsTitle,
                style: AppTypography.title,
              ),
            ),
            TextButton.icon(
              onPressed: state.visibleRecords.isEmpty
                  ? null
                  : () => _exportLoadedResults(context, state.visibleRecords),
              icon: const Icon(Icons.download),
              label: Text(l10n.adminReportsExportLoadedAction),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
        Text(
          l10n.adminReportsLoadedResultsExportNote,
          style: AppTypography.caption,
        ),
        const SizedBox(height: AppSpacing.s16),
        _RelationshipCardsSection(relationships: state.relationships),
        if (state.relationships.clients.isNotEmpty ||
            state.relationships.drivers.isNotEmpty ||
            state.relationships.vehicles.isNotEmpty ||
            state.relationships.routes.isNotEmpty)
          const SizedBox(height: AppSpacing.s16),
        if (state.isLoading)
          _LoadingState(message: l10n.adminReportsLoadingMessage)
        else if (state.failure != null)
          _ErrorState(
            title: l10n.adminReportsTripExplorerErrorTitle,
            actionLabel: l10n.adminReportsErrorAction,
            onRetry: controller.load,
          )
        else if (state.visibleRecords.isEmpty)
          state.hasActiveFilters
              ? FilterResultsEmptyState(
                  onResetFilters: controller.resetFilters,
                  onAdjustFilters: () =>
                      _openAdvancedFiltersSheet(context, state),
                )
              : _EmptyState(
                  title: l10n.adminReportsTripExplorerEmptyTitle,
                  description: l10n.adminReportsTripExplorerEmptyDescription,
                )
        else
          ...state.visibleRecords.map(
            (record) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s12),
              child: _TripExplorerCard(record: record),
            ),
          ),
        ReportsPaginationFooter(
          isLoadingMore: state.isLoadingMore,
          hasMore: state.hasMore,
          onLoadMore: controller.loadMore,
          partialExportNote: l10n.adminReportsLoadedResultsExportNote,
        ),
      ],
    );
  }

  Future<void> _openAdvancedFiltersSheet(
    BuildContext context,
    TripExplorerState state,
  ) async {
    final l10n = AppLocalizations.of(context);
    var selectedRange = state.dateRange;
    var clientFilterText = state.clientFilterText;
    var driverFilterText = state.driverFilterText;
    var vehicleFilterText = state.vehicleFilterText;
    var debtFilter = state.debtFilter;
    var tripStatus = state.tripStatus;
    await FiltersBottomSheet.show(
      context: context,
      title: l10n.listFiltersMoreAction,
      child: StatefulBuilder(
        builder: (context, setState) {
          final dateFormat = DateFormat.yMMMd(
            Localizations.localeOf(context).toString(),
          );
          final dateLabel =
              '${dateFormat.format(selectedRange.start)} — ${dateFormat.format(selectedRange.end)}';
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OutlinedButton(
                onPressed: () async {
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2023, 1, 1),
                    lastDate: DateTime.now(),
                    initialDateRange: selectedRange,
                    locale: Localizations.localeOf(context),
                  );
                  if (picked != null) {
                    setState(() => selectedRange = picked);
                  }
                },
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${l10n.adminReportsDateRangeLabel}\n$dateLabel',
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              DropdownButtonFormField<ReportDebtFilter>(
                initialValue: debtFilter,
                decoration: InputDecoration(
                  labelText: l10n.adminReportsDebtFilterLabel,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                    value: ReportDebtFilter.all,
                    child: Text(l10n.adminReportsDebtFilterAll),
                  ),
                  DropdownMenuItem(
                    value: ReportDebtFilter.withDebt,
                    child: Text(l10n.adminReportsDebtFilterWithDebt),
                  ),
                  DropdownMenuItem(
                    value: ReportDebtFilter.withoutDebt,
                    child: Text(l10n.adminReportsDebtFilterWithoutDebt),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => debtFilter = value);
                  }
                },
              ),
              const SizedBox(height: AppSpacing.s12),
              DropdownButtonFormField<String?>(
                initialValue: tripStatus?.name,
                decoration: InputDecoration(
                  labelText: l10n.adminReportsTripExplorerStatusLabel,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(l10n.listFiltersScopeAll),
                  ),
                  ...TripState.values.map(
                    (status) => DropdownMenuItem<String?>(
                      value: status.name,
                      child: Text(
                        _statusPresenter
                            .present(l10n: l10n, state: status)
                            .label,
                      ),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    tripStatus = value == null
                        ? null
                        : TripState.values.firstWhere(
                            (status) => status.name == value,
                          );
                  });
                },
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                initialValue: clientFilterText,
                decoration: InputDecoration(
                  labelText: l10n.adminReportsClientSearchLabel,
                  hintText: l10n.adminReportsTripExplorerClientHint,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (value) => clientFilterText = value,
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                initialValue: driverFilterText,
                decoration: InputDecoration(
                  labelText: l10n.adminReportsDriverSearchLabel,
                  hintText: l10n.adminReportsTripExplorerDriverHint,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (value) => driverFilterText = value,
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                initialValue: vehicleFilterText,
                decoration: InputDecoration(
                  labelText: l10n.adminReportsVehicleSearchLabel,
                  hintText: l10n.adminReportsTripExplorerVehicleHint,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (value) => vehicleFilterText = value,
              ),
            ],
          );
        },
      ),
      onClear: () {
        Navigator.of(context).pop();
        unawaited(
          ref.read(tripExplorerControllerProvider.notifier).resetFilters(),
        );
      },
      onApply: () {
        Navigator.of(context).pop();
        unawaited(
          ref
              .read(tripExplorerControllerProvider.notifier)
              .applyStructuredFilters(
                dateRange: selectedRange,
                clientFilterText: clientFilterText,
                driverFilterText: driverFilterText,
                vehicleFilterText: vehicleFilterText,
                debtFilter: debtFilter,
                tripStatus: tripStatus,
                clearTripStatus: tripStatus == null,
              ),
        );
      },
    );
  }

  Future<void> _exportLoadedResults(
    BuildContext context,
    List<TripExplorerRecord> records,
  ) async {
    final locale = Localizations.localeOf(context).toString();
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final shareAnchorBounds = _buildShareAnchorBounds(context);
    final csv = _buildCsv(locale, records);
    final shareOutcome = await ref
        .read(reportCsvShareServiceProvider)
        .shareCsv(
          csvContent: csv,
          baseFileName: 'explorador-viagens-resultados-carregados',
          subject: l10n.adminReportsTripExplorerTitle,
          shareAnchorBounds: shareAnchorBounds,
        );
    if (!mounted) {
      return;
    }
    switch (shareOutcome) {
      case ReportCsvShareOutcome.fallbackRequired:
        await _showExportDialog(this.context, csv);
        return;
      case ReportCsvShareOutcome.failed:
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.adminReportsExportError)),
        );
        return;
      case ReportCsvShareOutcome.shared:
      case ReportCsvShareOutcome.sharedUnknown:
      case ReportCsvShareOutcome.dismissed:
        return;
    }
  }

  String _buildCsv(String locale, List<TripExplorerRecord> records) {
    final rows = <List<String>>[
      <String>['export_scope', 'loaded_results_only'],
      <String>[
        'trip_id',
        'status',
        'transport_type',
        'requested_at',
        'client',
        'driver',
        'vehicle',
        'pickup',
        'destination',
        'distance_km',
        'duration_min',
        'wait_min',
        'final_cost',
        'debt',
      ],
      ...records.map((record) {
        return <String>[
          record.operational.tripId,
          record.operational.status.name,
          record.operational.transportType.name,
          record.operational.requestedAt?.toIso8601String() ?? '',
          record.relational.clientName,
          record.relational.driverName ?? '',
          record.relational.vehiclePlate ?? record.relational.vehicleName ?? '',
          record.operational.pickupAddress,
          record.operational.destinationAddress,
          record.operational.distanceKm.toStringAsFixed(1),
          record.operational.totalDuration.inMinutes.toString(),
          record.operational.waitDuration.inMinutes.toString(),
          _formatMoney(record.financial.finalCost, locale: locale),
          _formatMoney(record.financial.totalDebt, locale: locale),
        ];
      }),
    ];
    return rows.map(_csvRow).join('\n');
  }

  Future<void> _showExportDialog(BuildContext context, String csv) async {
    final l10n = AppLocalizations.of(context);
    final didCopy = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.adminReportsExportDialogTitle),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(child: SelectableText(csv)),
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
    if (!mounted || !(didCopy ?? false)) {
      return;
    }
    ScaffoldMessenger.of(this.context).showSnackBar(
      SnackBar(content: Text(l10n.adminReportsExportCopiedMessage)),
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

  String _csvRow(List<String> values) {
    return values.map((value) => '"${value.replaceAll('"', '""')}"').join(',');
  }

  String _formatMoney(Money? money, {required String locale}) {
    if (money == null) {
      return '';
    }
    return euroCurrencyFormatter.formatMoney(money, locale: locale);
  }
}

class _ExplorerTopFiltersBar extends StatelessWidget {
  const _ExplorerTopFiltersBar({
    required this.state,
    required this.onSearchChanged,
    required this.onDebtChipSelected,
    required this.onResetFilters,
    required this.onOpenAdvancedFilters,
  });

  final TripExplorerState state;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<Object> onDebtChipSelected;
  final VoidCallback onResetFilters;
  final VoidCallback onOpenAdvancedFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FilterBar<String>(
      searchValue: state.searchText,
      searchHint: l10n.adminReportsTripExplorerSearchHint,
      onSearchChanged: onSearchChanged,
      quickChips: [
        FilterBarChipOption<Object>(
          value: 'all',
          label: l10n.listFiltersScopeAll,
          isSelected: state.debtFilter == ReportDebtFilter.all,
        ),
        FilterBarChipOption<Object>(
          value: 'withDebt',
          label: l10n.adminReportsDebtFilterWithDebt,
          isSelected: state.debtFilter == ReportDebtFilter.withDebt,
        ),
        FilterBarChipOption<Object>(
          value: 'withoutDebt',
          label: l10n.adminReportsDebtFilterWithoutDebt,
          isSelected: state.debtFilter == ReportDebtFilter.withoutDebt,
        ),
      ],
      selectedSort: 'latest_desc',
      sortOptions: [
        FilterBarSortOption<String>(
          value: 'latest_desc',
          label: l10n.listFiltersSortNewest,
        ),
      ],
      hasActiveFilters: state.hasActiveFilters,
      onResetFilters: onResetFilters,
      onChipSelected: onDebtChipSelected,
      onSortSelected: (_) {},
      onMoreFiltersPressed: onOpenAdvancedFilters,
    );
  }
}

class _RelationshipCardsSection extends StatelessWidget {
  const _RelationshipCardsSection({
    required this.relationships,
  });

  final TripExplorerRelationships relationships;

  @override
  Widget build(BuildContext context) {
    if (relationships.clients.isEmpty &&
        relationships.drivers.isEmpty &&
        relationships.vehicles.isEmpty &&
        relationships.routes.isEmpty) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final scopeLabel = switch (relationships.scope) {
      ReportRelationshipScope.loadedResults =>
        l10n.adminReportsLoadedRelationshipsScope,
      ReportRelationshipScope.globalIndex =>
        l10n.adminReportsGlobalRelationshipsScope,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          scopeLabel,
          style: AppTypography.title,
        ),
        const SizedBox(height: AppSpacing.s8),
        Wrap(
          spacing: AppSpacing.s12,
          runSpacing: AppSpacing.s12,
          children: [
            if (relationships.clients.isNotEmpty)
              _RelationshipCard(
                title: l10n.adminReportsRelatedClientsTitle,
                items: relationships.clients,
              ),
            if (relationships.drivers.isNotEmpty)
              _RelationshipCard(
                title: l10n.adminReportsRelatedDriversTitle,
                items: relationships.drivers,
              ),
            if (relationships.vehicles.isNotEmpty)
              _RelationshipCard(
                title: l10n.adminReportsRelatedVehiclesTitle,
                items: relationships.vehicles,
              ),
            if (relationships.routes.isNotEmpty)
              _RelationshipCard(
                title: l10n.adminReportsRelatedRoutesTitle,
                items: relationships.routes,
              ),
          ],
        ),
      ],
    );
  }
}

class _RelationshipCard extends StatelessWidget {
  const _RelationshipCard({
    required this.title,
    required this.items,
  });

  final String title;
  final List<TripExplorerRelationshipCount> items;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Container(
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
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s6),
                child: Text('${item.label} (${item.tripCount})'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TripExplorerCard extends StatelessWidget {
  const _TripExplorerCard({required this.record});

  static const ManagerTripStatusPresenter _statusPresenter =
      ManagerTripStatusPresenter();

  final TripExplorerRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final statusPresentation = _statusPresenter.present(
      l10n: l10n,
      state: record.operational.status,
    );
    final requestedLabel = record.operational.requestedAt == null
        ? l10n.adminReportsTripExplorerNoTimestamp
        : DateFormat.yMMMd(
            locale,
          ).add_Hm().format(record.operational.requestedAt!);
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.s16),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        onTap: () {
          developer.log(
            'A abrir detalhe da viagem a partir do explorador.',
            name: 'AdminTripExplorerTab',
            error: {'tripId': record.operational.tripId},
          );
          Navigator.of(context).pushNamed(
            AppRoutes.managerTripDetail(record.operational.tripId),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      record.operational.tripId,
                      style: AppTypography.title,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s12,
                      vertical: AppSpacing.s6,
                    ),
                    decoration: BoxDecoration(
                      color: statusPresentation.backgroundColor,
                      borderRadius: BorderRadius.circular(AppSpacing.s32),
                    ),
                    child: Text(
                      statusPresentation.label,
                      style: AppTypography.caption.copyWith(
                        color: statusPresentation.foregroundColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                '${record.operational.transportType.name} • $requestedLabel',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: AppSpacing.s12),
              Text(
                '${record.relational.clientName} • ${record.relational.driverName ?? l10n.adminReportsTripExplorerNoDriver} • ${record.relational.vehiclePlate ?? record.relational.vehicleName ?? l10n.adminReportsTripExplorerNoVehicle}',
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                '${record.operational.pickupAddress} -> ${record.operational.destinationAddress}',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: AppSpacing.s12),
              Wrap(
                spacing: AppSpacing.s12,
                runSpacing: AppSpacing.s8,
                children: [
                  _MetricPill(
                    label: l10n.adminReportsColumnDistance,
                    value: NumberFormat(
                      '#0.0',
                      locale,
                    ).format(record.operational.distanceKm),
                  ),
                  _MetricPill(
                    label: l10n.adminReportsColumnDuration,
                    value: '${record.operational.totalDuration.inMinutes} min',
                  ),
                  _MetricPill(
                    label: l10n.adminReportsTripExplorerWaitLabel,
                    value: '${record.operational.waitDuration.inMinutes} min',
                  ),
                  _MetricPill(
                    label: l10n.adminReportsColumnCost,
                    value: _formatMoney(record.financial.finalCost, locale),
                  ),
                  _MetricPill(
                    label: l10n.adminReportsColumnDebt,
                    value: _formatMoney(record.financial.totalDebt, locale),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatMoney(Money? money, String locale) {
    if (money == null) {
      return '—';
    }
    return euroCurrencyFormatter.formatMoney(money, locale: locale);
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
      ),
      child: Text('$label: $value', style: AppTypography.caption),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s40),
        child: Column(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.s12),
            Text(message),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s24),
      child: Center(
        child: Column(
          children: [
            Text(title, style: AppTypography.title),
            const SizedBox(height: AppSpacing.s8),
            Text(
              description,
              style: AppTypography.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s24),
      child: Center(
        child: Column(
          children: [
            Text(title, style: AppTypography.title),
            const SizedBox(height: AppSpacing.s12),
            OutlinedButton(
              onPressed: onRetry,
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
