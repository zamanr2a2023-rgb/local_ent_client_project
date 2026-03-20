import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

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
import '../../../../admin/presentation/providers/admin_client_balances_provider.dart';
import '../../../../reports/application/providers/reports_domain_providers.dart';
import '../../../../reports/domain/entities/client_statement_entry.dart';
import '../../../../reports/domain/entities/client_statement_reconciliation.dart';
import '../../../../reports/domain/entities/client_statement_query.dart';
import '../../../../reports/domain/entities/report_csv_share_outcome.dart';
import '../../../../reports/presentation/providers/client_statement_controller.dart';
import '../../../domain/entities/client_balance_summary.dart';

import 'reports_pagination_footer.dart';

class AdminClientStatementTab extends ConsumerStatefulWidget {
  const AdminClientStatementTab({super.key});

  @override
  ConsumerState<AdminClientStatementTab> createState() =>
      _AdminClientStatementTabState();
}

class _AdminClientStatementTabState
    extends ConsumerState<AdminClientStatementTab> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(
      () => ref.read(clientStatementControllerProvider.notifier).initialize(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(clientStatementControllerProvider);
    final controller = ref.read(clientStatementControllerProvider.notifier);

    return ListView(
      key: const PageStorageKey<String>('admin-client-statement-tab'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s24,
        AppSpacing.s12,
        AppSpacing.s24,
        AppSpacing.s24,
      ),
      children: [
        _SelectedClientHeader(
          selectedClientName: state.selectedClientName,
          onChooseClient: () => _openClientPicker(context),
          onClearClient: state.hasSelectedClient
              ? controller.clearSelectedClient
              : null,
        ),
        const SizedBox(height: AppSpacing.s16),
        _StatementTopFiltersBar(
          state: state,
          onSearchChanged: controller.updateSearchText,
          onScopeChipSelected: (value) {
            final movementFilter = switch (value) {
              'credit' => ClientStatementMovementFilter.credit,
              'debit' => ClientStatementMovementFilter.debit,
              'manual' => ClientStatementMovementFilter.manualAdjustment,
              _ => ClientStatementMovementFilter.all,
            };
            unawaited(
              controller.applyFilters(
                dateRange: state.dateRange,
                movementFilter: movementFilter,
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
                l10n.adminReportsClientStatementResultsTitle,
                style: AppTypography.title,
              ),
            ),
            TextButton.icon(
              onPressed: state.visibleEntries.isEmpty
                  ? null
                  : () => _exportLoadedResults(context, state.visibleEntries),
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
        if (!state.hasSelectedClient)
          _EmptyState(
            title: l10n.adminReportsClientStatementSelectClientTitle,
            description:
                l10n.adminReportsClientStatementSelectClientDescription,
          )
        else ...[
          if (state.reconciliation != null)
            _ReconciliationCard(reconciliation: state.reconciliation!),
          const SizedBox(height: AppSpacing.s16),
          if (state.isLoading)
            _LoadingState(message: l10n.adminReportsLoadingMessage)
          else if (state.failure != null)
            _ErrorState(
              title: l10n.adminReportsClientStatementErrorTitle,
              actionLabel: l10n.adminReportsErrorAction,
              onRetry: controller.load,
            )
          else if (state.visibleEntries.isEmpty)
            state.hasActiveFilters
                ? FilterResultsEmptyState(
                    onResetFilters: controller.resetFilters,
                    onAdjustFilters: () =>
                        _openAdvancedFiltersSheet(context, state),
                  )
                : _EmptyState(
                    title: l10n.adminReportsClientStatementEmptyTitle,
                    description:
                        l10n.adminReportsClientStatementEmptyDescription,
                  )
          else
            ...state.visibleEntries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                child: _StatementEntryCard(entry: entry),
              ),
            ),
          ReportsPaginationFooter(
            isLoadingMore: state.isLoadingMore,
            hasMore: state.hasMore,
            onLoadMore: controller.loadMore,
            partialExportNote: l10n.adminReportsLoadedResultsExportNote,
          ),
        ],
      ],
    );
  }

  Future<void> _openClientPicker(BuildContext context) async {
    final selected = await showModalBottomSheet<ClientBalanceSummary>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const _ClientPickerSheet(),
    );
    if (!mounted || selected == null) {
      return;
    }
    await ref
        .read(clientStatementControllerProvider.notifier)
        .selectClient(
          clientId: selected.profile.id,
          clientName: selected.profile.name,
        );
  }

  Future<void> _openAdvancedFiltersSheet(
    BuildContext context,
    ClientStatementState state,
  ) async {
    final l10n = AppLocalizations.of(context);
    var selectedRange = state.dateRange;
    var movementFilter = state.movementFilter;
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
              DropdownButtonFormField<ClientStatementMovementFilter>(
                initialValue: movementFilter,
                decoration: InputDecoration(
                  labelText: l10n.adminReportsClientStatementMovementLabel,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                    value: ClientStatementMovementFilter.all,
                    child: Text(l10n.listFiltersScopeAll),
                  ),
                  DropdownMenuItem(
                    value: ClientStatementMovementFilter.credit,
                    child: Text(l10n.adminReportsClientStatementFilterCredit),
                  ),
                  DropdownMenuItem(
                    value: ClientStatementMovementFilter.debit,
                    child: Text(l10n.adminReportsClientStatementFilterDebit),
                  ),
                  DropdownMenuItem(
                    value: ClientStatementMovementFilter.tripCharge,
                    child: Text(
                      l10n.adminReportsClientStatementFilterTripCharge,
                    ),
                  ),
                  DropdownMenuItem(
                    value: ClientStatementMovementFilter.extensionCharge,
                    child: Text(
                      l10n.adminReportsClientStatementFilterExtension,
                    ),
                  ),
                  DropdownMenuItem(
                    value: ClientStatementMovementFilter.manualAdjustment,
                    child: Text(l10n.adminReportsClientStatementFilterManual),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => movementFilter = value);
                  }
                },
              ),
            ],
          );
        },
      ),
      onClear: () {
        Navigator.of(context).pop();
        unawaited(
          ref.read(clientStatementControllerProvider.notifier).resetFilters(),
        );
      },
      onApply: () {
        Navigator.of(context).pop();
        unawaited(
          ref
              .read(clientStatementControllerProvider.notifier)
              .applyFilters(
                dateRange: selectedRange,
                movementFilter: movementFilter,
              ),
        );
      },
    );
  }

  Future<void> _exportLoadedResults(
    BuildContext context,
    List<ClientStatementEntry> entries,
  ) async {
    final locale = Localizations.localeOf(context).toString();
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final shareAnchorBounds = _buildShareAnchorBounds(context);
    final csv = _buildCsv(locale, entries);
    final shareOutcome = await ref
        .read(reportCsvShareServiceProvider)
        .shareCsv(
          csvContent: csv,
          baseFileName: 'extrato-cliente-resultados-carregados',
          subject: l10n.adminReportsClientStatementTitle,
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

  String _buildCsv(String locale, List<ClientStatementEntry> entries) {
    final rows = <List<String>>[
      <String>['export_scope', 'loaded_results_only'],
      <String>[
        'entry_id',
        'created_at',
        'type',
        'reason',
        'delta',
        'client',
        'trip_id',
        'driver',
        'vehicle',
        'pickup',
        'destination',
      ],
      ...entries.map((entry) {
        return <String>[
          entry.operational.entryId,
          entry.operational.createdAt?.toIso8601String() ?? '',
          entry.operational.type.name,
          entry.operational.reason,
          _formatMoney(entry.financial.delta, locale: locale),
          entry.relational.clientName,
          entry.relational.tripId ?? '',
          entry.relational.driverName ?? '',
          entry.relational.vehicleName ?? '',
          entry.relational.pickupAddress ?? '',
          entry.relational.destinationAddress ?? '',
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

  String _formatMoney(Money money, {required String locale}) {
    return euroCurrencyFormatter.formatMoney(money, locale: locale);
  }
}

class _SelectedClientHeader extends StatelessWidget {
  const _SelectedClientHeader({
    required this.selectedClientName,
    required this.onChooseClient,
    required this.onClearClient,
  });

  final String? selectedClientName;
  final VoidCallback onChooseClient;
  final VoidCallback? onClearClient;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasSelectedClient =
        selectedClientName != null && selectedClientName!.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.adminReportsClientStatementClientLabel,
                  style: AppTypography.caption,
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  hasSelectedClient
                      ? selectedClientName!
                      : l10n.adminReportsClientStatementNoClientSelected,
                  style: AppTypography.body,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onChooseClient,
            child: Text(l10n.adminReportsClientStatementChooseClientAction),
          ),
          if (onClearClient != null)
            IconButton(
              onPressed: onClearClient,
              icon: const Icon(Icons.close),
              tooltip: l10n.listFiltersResetAction,
            ),
        ],
      ),
    );
  }
}

class _StatementTopFiltersBar extends StatelessWidget {
  const _StatementTopFiltersBar({
    required this.state,
    required this.onSearchChanged,
    required this.onScopeChipSelected,
    required this.onResetFilters,
    required this.onOpenAdvancedFilters,
  });

  final ClientStatementState state;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<Object> onScopeChipSelected;
  final VoidCallback onResetFilters;
  final VoidCallback onOpenAdvancedFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FilterBar<String>(
      searchValue: state.searchText,
      searchHint: l10n.adminReportsClientStatementSearchHint,
      onSearchChanged: onSearchChanged,
      quickChips: [
        FilterBarChipOption<Object>(
          value: 'all',
          label: l10n.listFiltersScopeAll,
          isSelected: state.movementFilter == ClientStatementMovementFilter.all,
        ),
        FilterBarChipOption<Object>(
          value: 'credit',
          label: l10n.adminReportsClientStatementFilterCredit,
          isSelected:
              state.movementFilter == ClientStatementMovementFilter.credit,
        ),
        FilterBarChipOption<Object>(
          value: 'debit',
          label: l10n.adminReportsClientStatementFilterDebit,
          isSelected:
              state.movementFilter == ClientStatementMovementFilter.debit,
        ),
        FilterBarChipOption<Object>(
          value: 'manual',
          label: l10n.adminReportsClientStatementFilterManual,
          isSelected:
              state.movementFilter ==
              ClientStatementMovementFilter.manualAdjustment,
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
      onChipSelected: onScopeChipSelected,
      onSortSelected: (_) {},
      onMoreFiltersPressed: onOpenAdvancedFilters,
    );
  }
}

class _ReconciliationCard extends StatelessWidget {
  const _ReconciliationCard({
    required this.reconciliation,
  });

  final ClientStatementReconciliation reconciliation;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
      ),
      child: Wrap(
        spacing: AppSpacing.s12,
        runSpacing: AppSpacing.s12,
        children: [
          _SummaryTile(
            label: l10n.adminReportsClientStatementOpeningBalance,
            value: _formatMoney(reconciliation.openingBalance, locale),
          ),
          _SummaryTile(
            label: l10n.adminReportsClientStatementCreditsTotal,
            value: _formatMoney(reconciliation.creditsTotal, locale),
          ),
          _SummaryTile(
            label: l10n.adminReportsClientStatementDebitsTotal,
            value: _formatMoney(reconciliation.debitsTotal, locale),
          ),
          _SummaryTile(
            label: l10n.adminReportsClientStatementClosingBalance,
            value: _formatMoney(reconciliation.closingBalance, locale),
          ),
          _SummaryTile(
            label: l10n.adminReportsClientStatementDebtAtEnd,
            value: _formatMoney(reconciliation.debtAtPeriodEnd, locale),
          ),
        ],
      ),
    );
  }

  String _formatMoney(Money money, String locale) {
    return euroCurrencyFormatter.formatMoney(money, locale: locale);
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 180),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppSpacing.s12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.caption),
            const SizedBox(height: AppSpacing.s4),
            Text(value, style: AppTypography.body),
          ],
        ),
      ),
    );
  }
}

class _StatementEntryCard extends StatelessWidget {
  const _StatementEntryCard({
    required this.entry,
  });

  final ClientStatementEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _typeLabel(l10n, entry.operational.type),
                  style: AppTypography.title,
                ),
              ),
              Text(
                entry.operational.createdAt == null
                    ? l10n.adminReportsTripExplorerNoTimestamp
                    : DateFormat.yMMMd(
                        locale,
                      ).add_Hm().format(entry.operational.createdAt!),
                style: AppTypography.caption,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            entry.operational.reason,
            style: AppTypography.body,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            euroCurrencyFormatter.formatMoney(
              entry.financial.delta,
              locale: locale,
            ),
            style: AppTypography.body.copyWith(
              color: entry.financial.isCredit
                  ? AppColors.success
                  : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            _contextLabel(l10n, entry),
            style: AppTypography.bodySmall,
          ),
        ],
      ),
    );
  }

  String _typeLabel(
    AppLocalizations l10n,
    ClientStatementEntryType type,
  ) {
    switch (type) {
      case ClientStatementEntryType.tripCharge:
        return l10n.adminReportsClientStatementFilterTripCharge;
      case ClientStatementEntryType.extensionCharge:
        return l10n.adminReportsClientStatementFilterExtension;
      case ClientStatementEntryType.manualAdjustment:
        return l10n.adminReportsClientStatementFilterManual;
      case ClientStatementEntryType.otherCredit:
        return l10n.adminReportsClientStatementFilterCredit;
      case ClientStatementEntryType.otherDebit:
        return l10n.adminReportsClientStatementFilterDebit;
    }
  }

  String _contextLabel(
    AppLocalizations l10n,
    ClientStatementEntry entry,
  ) {
    if (entry.relational.tripId == null) {
      return entry.audit.referenceLabel ??
          l10n.adminReportsClientStatementNoContext;
    }
    final driver =
        entry.relational.driverName ?? l10n.adminReportsTripExplorerNoDriver;
    final vehicle =
        entry.relational.vehicleName ?? l10n.adminReportsTripExplorerNoVehicle;
    final pickup = entry.relational.pickupAddress ?? '';
    final destination = entry.relational.destinationAddress ?? '';
    return '${entry.relational.tripId} • $driver • $vehicle • $pickup -> $destination';
  }
}

class _ClientPickerSheet extends ConsumerStatefulWidget {
  const _ClientPickerSheet();

  @override
  ConsumerState<_ClientPickerSheet> createState() => _ClientPickerSheetState();
}

class _ClientPickerSheetState extends ConsumerState<_ClientPickerSheet> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final balancesAsync = ref.watch(adminClientBalancesProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.adminReportsClientStatementChooseClientAction,
              style: AppTypography.title,
            ),
            const SizedBox(height: AppSpacing.s12),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.adminReportsClientStatementClientSearchHint,
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.s12),
            Flexible(
              child: balancesAsync.when(
                data: (balances) {
                  final query = _normalize(_searchController.text);
                  final filtered = balances
                      .where((summary) {
                        if (query.isEmpty) {
                          return true;
                        }
                        final values = <String>[
                          summary.profile.id,
                          summary.profile.name,
                          summary.profile.phone,
                          summary.profile.email,
                        ];
                        return values.any(
                          (value) => _normalize(value).contains(query),
                        );
                      })
                      .toList(growable: false);
                  if (filtered.isEmpty) {
                    return Center(
                      child: Text(
                        l10n.adminReportsClientStatementNoClientResults,
                      ),
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.s8),
                    itemBuilder: (context, index) {
                      final summary = filtered[index];
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSpacing.s12),
                          side: const BorderSide(color: AppColors.divider),
                        ),
                        title: Text(summary.profile.name),
                        subtitle: Text(summary.profile.email),
                        onTap: () => Navigator.of(context).pop(summary),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(
                  child: Text(l10n.adminReportsClientStatementErrorTitle),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _normalize(String? value) {
    if (value == null) {
      return '';
    }
    return value.trim().toLowerCase();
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
