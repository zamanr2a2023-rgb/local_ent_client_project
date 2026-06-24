import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../../../../core/domain/entities/share_anchor_bounds.dart';
import '../../../../../core/domain/value_objects/money.dart';
import '../../../../../core/services/currency_formatter.dart';
import '../../formatters/report_export_metadata_builder.dart';
import '../../formatters/report_identity_presenter.dart';
import '../../../../../features/auth/application/providers/auth_domain_providers.dart';
import '../../../../../features/reports/domain/entities/client_statement_entry.dart';
import '../../../../../features/reports/domain/entities/client_statement_query.dart';
import '../../../../../features/reports/domain/entities/client_statement_reconciliation.dart';
import '../../../../../features/reports/domain/entities/report_export_document.dart';
import '../../../../../features/reports/domain/entities/report_export_format.dart';
import '../../../../../features/reports/presentation/providers/client_statement_controller.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../features/reports/presentation/providers/report_export_controller.dart';
import '../../providers/admin_client_balances_provider.dart';
import '../../../domain/entities/client_balance_summary.dart';
import 'report_workspace_sections.dart';

const ReportExportMetadataBuilder _clientMetadataBuilder =
    ReportExportMetadataBuilder();
const ReportIdentityPresenter _clientIdentityPresenter =
    ReportIdentityPresenter();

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
    final state = ref.watch(clientStatementControllerProvider);
    final exportState = ref.watch(reportExportControllerProvider);
    final canExport =
        !state.isLoading && state.failure == null && state.generatedAt != null;

    return ListView(
      key: const PageStorageKey<String>('admin-client-statement-tab'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s12,
        AppSpacing.s16,
        AppSpacing.s24,
      ),
      children: [
        _SelectedClientHeader(
          selectedClientName: state.selectedClientName,
          onChooseClient: () => _openClientPicker(context),
          onClearClient: state.hasSelectedClient
              ? () => ref
                    .read(clientStatementControllerProvider.notifier)
                    .clearSelectedClient()
              : null,
        ),
        const SizedBox(height: AppSpacing.s16),
        _StatementFiltersCard(
          state: state,
          onMovementFilterChanged: (filter) {
            ref
                .read(clientStatementControllerProvider.notifier)
                .applyFilters(
                  dateRange: state.dateRange,
                  movementFilter: filter,
                );
          },
          onOpenAdvancedFilters: () => _openFiltersSheet(context, state),
          onReset: () => ref
              .read(clientStatementControllerProvider.notifier)
              .resetFilters(),
        ),
        const SizedBox(height: AppSpacing.s16),
        ReportContextCard(
          title: 'Extrato do Cliente',
          subtitle: state.selectedClientName ?? 'Todos os clientes',
          lines: _buildContextLines(context, state),
        ),
        if (!state.isDatasetComplete) ...[
          const SizedBox(height: AppSpacing.s12),
          const _WarningCard(
            message:
                'O universo filtrado ainda não está materializado por completo. Refine período e/ou tipo de movimento para desbloquear a exportação.',
          ),
        ],
        const SizedBox(height: AppSpacing.s16),
        ReportPreparedExportPanel(
          description:
              'Usa os filtros atuais e inclui ${state.visibleEntries.length} movimentos materializados.',
          isDatasetComplete: state.isDatasetComplete,
          isExporting: exportState.isExporting,
          onExportCsv: canExport
              ? () => _export(context, state, ReportExportFormat.csv)
              : null,
          onExportXlsx: canExport
              ? () => _export(context, state, ReportExportFormat.xlsx)
              : null,
        ),
        const SizedBox(height: AppSpacing.s16),
        if (state.reconciliation != null)
          ReportKpiStrip(items: _buildKpiItems(context, state.reconciliation!)),
        const SizedBox(height: AppSpacing.s16),
        const ReportSectionHeader(title: 'Movimentos'),
        const SizedBox(height: AppSpacing.s12),
        if (state.isLoading)
          const _InfoCard(message: 'A carregar extrato do cliente...')
        else if (state.failure != null)
          _RetryCard(
            message: 'Não foi possível carregar o extrato do cliente.',
            onRetry: () =>
                ref.read(clientStatementControllerProvider.notifier).load(),
          )
        else if (state.visibleEntries.isEmpty)
          const _InfoCard(message: 'Sem movimentos para estes filtros.')
        else
          _StatementTable(
            entries: state.visibleEntries,
            onRowSelected: (entry) => _showEntrySheet(context, entry),
          ),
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

  Future<void> _openFiltersSheet(
    BuildContext context,
    ClientStatementState state,
  ) async {
    var selectedRange = state.dateRange;
    var movementFilter = state.movementFilter;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final l10n = AppLocalizations.of(context);
            final locale = Localizations.localeOf(context).toString();
            final dateFormat = DateFormat.yMMMd(locale);
            return Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.s24,
                right: AppSpacing.s24,
                top: AppSpacing.s24,
                bottom:
                    MediaQuery.of(context).viewInsets.bottom + AppSpacing.s24,
              ),
              child: ListView(
                shrinkWrap: true,
                children: [
                  Text(
                    l10n.adminStatementStructuredFiltersTitle,
                    style: AppTypography.title,
                  ),
                  const SizedBox(height: AppSpacing.s16),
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
                        'Período\n${dateFormat.format(selectedRange.start)} — ${dateFormat.format(selectedRange.end)}',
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
                        child: Text(l10n.adminReportsDebtFilterAll),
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
                        child:
                            Text(l10n.adminReportsClientStatementFilterTripCharge),
                      ),
                      DropdownMenuItem(
                        value: ClientStatementMovementFilter.extensionCharge,
                        child: Text(
                          l10n.adminReportsClientStatementFilterExtension,
                        ),
                      ),
                      DropdownMenuItem(
                        value: ClientStatementMovementFilter.manualAdjustment,
                        child:
                            Text(l10n.adminReportsClientStatementFilterManual),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => movementFilter = value);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(l10n.adminReportsDateRangeCancel),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            ref
                                .read(
                                  clientStatementControllerProvider.notifier,
                                )
                                .applyFilters(
                                  dateRange: selectedRange,
                                  movementFilter: movementFilter,
                                );
                          },
                          child: Text(l10n.adminReportsDateRangeConfirm),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _export(
    BuildContext context,
    ClientStatementState state,
    ReportExportFormat format,
  ) async {
    if (!state.isDatasetComplete) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'O universo filtrado ainda não está materializado por completo. Refine período e/ou tipo de movimento para desbloquear a exportação.',
          ),
        ),
      );
      return;
    }
    final document = _buildExportDocument(state);
    await ref
        .read(reportExportControllerProvider.notifier)
        .exportDocument(
          document: document,
          format: format,
          shareAnchorBounds: _buildShareAnchorBounds(context),
        );
    if (!context.mounted) {
      return;
    }
    final exportState = ref.read(reportExportControllerProvider);
    final message = exportState.hasError
        ? 'Não foi possível exportar o extrato do cliente.'
        : format == ReportExportFormat.csv
        ? 'CSV exportado com sucesso.'
        : 'XLSX exportado com sucesso.';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    ref.read(reportExportControllerProvider.notifier).clear();
  }

  ReportExportDocument _buildExportDocument(ClientStatementState state) {
    return ReportExportDocument(
      title: 'Extrato do Cliente',
      baseFileName: state.hasSelectedClient
          ? 'extrato-cliente'
          : 'extrato-clientes',
      metadata: _buildMetadata(state),
      columns: _statementExportColumns,
      rows: state.visibleEntries
          .map(_statementExportRow)
          .toList(growable: false),
    );
  }

  List<ReportExportMetadataEntry> _buildMetadata(ClientStatementState state) {
    final generatedAt = state.generatedAt ?? DateTime.now();
    final generatedBy =
        ref.read(getCurrentUserEmailProvider)() ??
        ref.read(getCurrentUserIdProvider)() ??
        'unknown';
    return _clientMetadataBuilder.build(
      reportId: 'client-statement-${generatedAt.microsecondsSinceEpoch}',
      schemaVersion: 'reports_v2',
      workspace: 'Extrato do Cliente',
      mode: 'ledger_reconciliation',
      selectedEntity: state.hasSelectedClient
          ? state.selectedClientName ??
                _clientIdentityPresenter.entityReference(
                  state.selectedClientId,
                  entityLabel: 'Cliente',
                )
          : 'Todos os clientes',
      periodStart: state.dateRange.start,
      periodEnd: state.dateRange.end,
      timezone: _timezoneLabel(DateTime.now()),
      generatedAt: generatedAt,
      generatedBy: generatedBy,
      filtersApplied: [
        if (state.hasSelectedClient)
          'cliente=${state.selectedClientName ?? _clientIdentityPresenter.entityReference(state.selectedClientId, entityLabel: 'Ref.')}'
        else
          'âmbito=todos os clientes',
        if (state.movementFilter != ClientStatementMovementFilter.all)
          'movimento=${_movementFilterLabel(state.movementFilter)}',
      ].join(' | '),
      rowCount: state.visibleEntries.length,
      isDatasetComplete: state.isDatasetComplete,
      disclaimer:
          'Relatório operacional interno. Não constitui fatura, recibo legal nem extrato de payout.',
    );
  }

  Future<void> _showEntrySheet(
    BuildContext context,
    ClientStatementEntry entry,
  ) {
    final locale = Localizations.localeOf(context).toString();
    final formatter = CurrencyFormatter();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: ListView(
            shrinkWrap: true,
            children: [
              Text(
                _clientIdentityPresenter.movementReference(
                  entry.operational.entryId,
                ),
                style: AppTypography.title,
              ),
              const SizedBox(height: AppSpacing.s16),
              _DetailLine(
                label: 'ID técnico',
                value: _clientIdentityPresenter.technicalId(
                  entry.operational.entryId,
                ),
              ),
              _DetailLine(label: 'Tipo', value: entry.operational.type.name),
              _DetailLine(label: 'Motivo', value: entry.operational.reason),
              _DetailLine(label: 'Cliente', value: entry.relational.clientName),
              _DetailLine(
                label: 'Delta',
                value: formatter.formatMoney(
                  entry.financial.delta,
                  locale: locale,
                ),
              ),
              _DetailLine(
                label: 'Saldo após',
                value: _formatMoney(
                  entry.financial.runningBalanceAfterEntry,
                  locale,
                  formatter,
                ),
              ),
              _DetailLine(
                label: 'Viagem',
                value:
                    entry.audit.referenceLabel ??
                    _clientIdentityPresenter.tripReference(
                      entry.relational.tripId,
                    ),
              ),
              _DetailLine(
                label: 'ID técnico da viagem',
                value: _clientIdentityPresenter.technicalId(
                  entry.relational.tripId,
                ),
              ),
              _DetailLine(
                label: 'Motorista',
                value: entry.relational.driverName ?? '—',
              ),
              _DetailLine(
                label: 'Viatura',
                value: entry.relational.vehicleName ?? '—',
              ),
              _DetailLine(
                label: 'Pickup',
                value: entry.relational.pickupAddress ?? '—',
              ),
              _DetailLine(
                label: 'Destino',
                value: entry.relational.destinationAddress ?? '—',
              ),
              _DetailLine(label: 'Fonte', value: entry.audit.source ?? '—'),
              _DetailLine(
                label: 'Admin',
                value: entry.audit.adminName ?? entry.audit.adminId ?? '—',
              ),
            ],
          ),
        );
      },
    );
  }

  List<String> _buildContextLines(
    BuildContext context,
    ClientStatementState state,
  ) {
    final locale = Localizations.localeOf(context).toString();
    final dateFormat = DateFormat.yMMMd(locale);
    final timeFormat = DateFormat.Hm(locale);
    final generatedAt = state.generatedAt;
    return [
      'Âmbito: ${state.selectedClientName ?? 'Todos os clientes'}',
      'Período: ${dateFormat.format(state.dateRange.start)} — ${dateFormat.format(state.dateRange.end)}',
      'Atualizado: ${generatedAt == null ? 'por gerar' : '${dateFormat.format(generatedAt)} ${timeFormat.format(generatedAt)}'}',
      'Movimento: ${_movementFilterLabel(state.movementFilter)}',
      'Estado dos dados: ${_clientMetadataBuilder.sourceState(state.isDatasetComplete)}',
    ];
  }

  List<ReportKpiItem> _buildKpiItems(
    BuildContext context,
    ClientStatementReconciliation reconciliation,
  ) {
    final locale = Localizations.localeOf(context).toString();
    final formatter = CurrencyFormatter();
    return [
      ReportKpiItem(
        label: 'Saldo inicial',
        value: formatter.formatMoney(
          reconciliation.openingBalance,
          locale: locale,
        ),
        tooltip:
            'Saldo do cliente no início do período selecionado, antes dos movimentos mostrados.',
      ),
      ReportKpiItem(
        label: 'Créditos',
        value: formatter.formatMoney(
          reconciliation.creditsTotal,
          locale: locale,
        ),
        tooltip:
            'Total de movimentos a favor do cliente dentro do período filtrado.',
      ),
      ReportKpiItem(
        label: 'Débitos',
        value: formatter.formatMoney(
          reconciliation.debitsTotal,
          locale: locale,
        ),
        tooltip:
            'Total de movimentos debitados ao cliente no período selecionado.',
      ),
      ReportKpiItem(
        label: 'Saldo final',
        value: formatter.formatMoney(
          reconciliation.closingBalance,
          locale: locale,
        ),
        tooltip:
            'Saldo do cliente no fim do período, após aplicar todos os movimentos filtrados.',
      ),
      ReportKpiItem(
        label: 'Dívida no fim',
        value: formatter.formatMoney(
          reconciliation.debtAtPeriodEnd,
          locale: locale,
        ),
        tooltip:
            'Montante em dívida que permanece em aberto no final do período selecionado.',
      ),
    ];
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
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s8),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.adminStatementScopeTitle, style: AppTypography.label),
                const SizedBox(height: AppSpacing.s6),
                Text(
                  selectedClientName ?? l10n.adminStatementAllClientsButton,
                  style: AppTypography.title,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          FilledButton.tonalIcon(
            onPressed: onChooseClient,
            icon: const Icon(Icons.person_search, size: 18),
            label: Text(l10n.adminReportsColumnClient),
          ),
          if (onClearClient != null) ...[
            const SizedBox(width: AppSpacing.s4),
            IconButton(
              onPressed: onClearClient,
              tooltip: l10n.adminStatementAllClientsButton,
              icon: const Icon(Icons.close),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatementFiltersCard extends StatelessWidget {
  const _StatementFiltersCard({
    required this.state,
    required this.onMovementFilterChanged,
    required this.onOpenAdvancedFilters,
    required this.onReset,
  });

  final ClientStatementState state;
  final ValueChanged<ClientStatementMovementFilter> onMovementFilterChanged;
  final VoidCallback onOpenAdvancedFilters;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
              Expanded(
                child: Text(
                  l10n.adminStatementFiltersPresetsTitle,
                  style: AppTypography.title,
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: onOpenAdvancedFilters,
                icon: const Icon(Icons.tune, size: 18),
                label: Text(l10n.adminReportsFiltersTitle),
              ),
              const SizedBox(width: AppSpacing.s4),
              IconButton(
                onPressed: onReset,
                tooltip: l10n.adminOpsPanoramaClearFiltersTooltip,
                icon: const Icon(Icons.restart_alt),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(l10n.adminReportsDebtFilterAll),
                  selected:
                      state.movementFilter == ClientStatementMovementFilter.all,
                  onSelected: (_) => onMovementFilterChanged(
                    ClientStatementMovementFilter.all,
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                ChoiceChip(
                  label: Text(l10n.adminReportsClientStatementFilterCredit),
                  selected:
                      state.movementFilter ==
                      ClientStatementMovementFilter.credit,
                  onSelected: (_) => onMovementFilterChanged(
                    ClientStatementMovementFilter.credit,
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                ChoiceChip(
                  label: Text(l10n.adminReportsClientStatementFilterDebit),
                  selected:
                      state.movementFilter ==
                      ClientStatementMovementFilter.debit,
                  onSelected: (_) => onMovementFilterChanged(
                    ClientStatementMovementFilter.debit,
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                ChoiceChip(
                  label: Text(l10n.adminStatementManualChip),
                  selected:
                      state.movementFilter ==
                      ClientStatementMovementFilter.manualAdjustment,
                  onSelected: (_) => onMovementFilterChanged(
                    ClientStatementMovementFilter.manualAdjustment,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatementTable extends StatelessWidget {
  const _StatementTable({
    required this.entries,
    required this.onRowSelected,
  });

  final List<ClientStatementEntry> entries;
  final ValueChanged<ClientStatementEntry> onRowSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ReportHorizontalTableViewport(
      scrollKey: const PageStorageKey<String>(
        'admin-client-statement-table-scroll',
      ),
      minTableWidth: 1260,
      child: PaginatedDataTable(
        key: const PageStorageKey<String>('admin-client-statement-table'),
        header: Text(l10n.adminStatementHeaderTitle),
        rowsPerPage: 10,
        columns: [
          DataColumn(label: Text(l10n.adminStatementDateColumn)),
          DataColumn(label: Text(l10n.adminStatementMovementColumn)),
          DataColumn(label: Text(l10n.adminStatementClientColumn)),
          DataColumn(label: Text(l10n.adminStatementTypeColumn)),
          DataColumn(label: Text(l10n.adminStatementReasonColumn)),
          DataColumn(label: Text(l10n.adminStatementDeltaColumn)),
          DataColumn(label: Text(l10n.adminStatementBalanceAfterColumn)),
          DataColumn(label: Text(l10n.adminStatementTripColumn)),
          DataColumn(label: Text(l10n.adminStatementDriverColumn)),
          DataColumn(label: Text(l10n.adminStatementVehicleColumn)),
        ],
        source: _StatementRowsDataSource(
          context: context,
          entries: entries,
          onRowSelected: onRowSelected,
        ),
      ),
    );
  }
}

class _StatementRowsDataSource extends DataTableSource {
  _StatementRowsDataSource({
    required this.context,
    required this.entries,
    required this.onRowSelected,
  });

  final BuildContext context;
  final List<ClientStatementEntry> entries;
  final ValueChanged<ClientStatementEntry> onRowSelected;
  final CurrencyFormatter _formatter = CurrencyFormatter();

  @override
  DataRow? getRow(int index) {
    if (index >= entries.length) {
      return null;
    }
    final entry = entries[index];
    final locale = Localizations.localeOf(context).toString();
    return DataRow.byIndex(
      index: index,
      onSelectChanged: (_) => onRowSelected(entry),
      cells: [
        DataCell(Text(_formatDateTime(entry.operational.createdAt, locale))),
        DataCell(
          Text(
            _clientIdentityPresenter.movementReference(
              entry.operational.entryId,
            ),
          ),
        ),
        DataCell(Text(entry.relational.clientName)),
        DataCell(Text(entry.operational.type.name)),
        DataCell(Text(entry.operational.reason)),
        DataCell(
          Text(_formatter.formatMoney(entry.financial.delta, locale: locale)),
        ),
        DataCell(
          Text(
            _formatMoney(
              entry.financial.runningBalanceAfterEntry,
              locale,
              _formatter,
            ),
          ),
        ),
        DataCell(
          Text(
            entry.audit.referenceLabel ??
                _clientIdentityPresenter.tripReference(entry.relational.tripId),
          ),
        ),
        DataCell(Text(entry.relational.driverName ?? '—')),
        DataCell(Text(entry.relational.vehicleName ?? '—')),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => entries.length;

  @override
  int get selectedRowCount => 0;
}

class _ClientPickerSheet extends ConsumerStatefulWidget {
  const _ClientPickerSheet();

  @override
  ConsumerState<_ClientPickerSheet> createState() => _ClientPickerSheetState();
}

class _ClientPickerSheetState extends ConsumerState<_ClientPickerSheet> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final clientsAsync = ref.watch(adminClientBalancesProvider);
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.s24,
        right: AppSpacing.s24,
        top: AppSpacing.s24,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.s24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: l10n.adminClientStatementSearchHint,
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: AppSpacing.s16),
          Flexible(
            child: clientsAsync.when(
              data: (clients) {
                final filtered = clients
                    .where((client) {
                      final needle = _query.trim().toLowerCase();
                      if (needle.isEmpty) {
                        return true;
                      }
                      return client.profile.name.toLowerCase().contains(
                            needle,
                          ) ||
                          client.profile.id.toLowerCase().contains(needle);
                    })
                    .toList(growable: false);
                if (filtered.isEmpty) {
                  return Center(
                    child: Text(l10n.adminStatementNoClientFound),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final client = filtered[index];
                    return ListTile(
                      title: Text(client.profile.name),
                      subtitle: Text(client.profile.id),
                      onTap: () => Navigator.of(context).pop(client),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Text(l10n.adminStatementClientLoadError),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Text('$label: $value'),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Text(message),
    );
  }
}

class _RetryCard extends StatelessWidget {
  const _RetryCard({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message),
          const SizedBox(height: AppSpacing.s12),
          FilledButton(
            onPressed: onRetry,
            child: Text(l10n.retryActionLabel),
          ),
        ],
      ),
    );
  }
}

class _WarningCard extends StatelessWidget {
  const _WarningCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.warning.withAlpha(24),
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.warning),
      ),
      child: Text(message),
    );
  }
}

String _formatDateTime(DateTime? value, String locale) {
  if (value == null) {
    return '—';
  }
  return DateFormat.yMd(locale).add_Hm().format(value);
}

String _formatMoney(
  Money? money,
  String locale,
  CurrencyFormatter formatter,
) {
  if (money == null) {
    return '—';
  }
  return formatter.formatMoney(money, locale: locale);
}

String _timezoneLabel(DateTime value) {
  final offset = value.timeZoneOffset;
  final sign = offset.isNegative ? '-' : '+';
  final hours = offset.inHours.abs().toString().padLeft(2, '0');
  final minutes = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
  return '${value.timeZoneName} ($sign$hours:$minutes)';
}

String _movementFilterLabel(ClientStatementMovementFilter filter) {
  return switch (filter) {
    ClientStatementMovementFilter.all => 'Todos',
    ClientStatementMovementFilter.credit => 'Crédito',
    ClientStatementMovementFilter.debit => 'Débito',
    ClientStatementMovementFilter.tripCharge => 'Cobrança de viagem',
    ClientStatementMovementFilter.extensionCharge => 'Cobrança de extensão',
    ClientStatementMovementFilter.manualAdjustment => 'Ajuste manual',
  };
}

ShareAnchorBounds? _buildShareAnchorBounds(BuildContext context) {
  final renderObject = context.findRenderObject();
  if (renderObject is! RenderBox || !renderObject.hasSize) {
    developer.log(
      'Share anchor indisponível para exportação.',
      name: 'AdminClientStatementTab',
    );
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

const List<ReportExportColumn> _statementExportColumns = [
  ReportExportColumn(
    key: 'entryReference',
    label: 'Movimento',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'entryId',
    label: 'ID técnico do movimento',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'createdAt',
    label: 'Data',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'type',
    label: 'Tipo',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'reason',
    label: 'Motivo',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'deltaMinor',
    label: 'Delta (minor)',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'currency',
    label: 'currency',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'runningBalanceAfterMinor',
    label: 'runningBalanceAfterMinor',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'clientId',
    label: 'ID técnico do cliente',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'clientName',
    label: 'Cliente',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'tripReference',
    label: 'Viagem',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'tripId',
    label: 'ID técnico da viagem',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'driverId',
    label: 'ID técnico do motorista',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'driverName',
    label: 'Motorista',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'vehicleId',
    label: 'ID técnico da viatura',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'vehicleName',
    label: 'Viatura',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'pickupAddress',
    label: 'pickupAddress',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'destinationAddress',
    label: 'destinationAddress',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'extensionCycleIndex',
    label: 'extensionCycleIndex',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'adminId',
    label: 'adminId',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'adminName',
    label: 'adminName',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'source',
    label: 'source',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'referenceLabel',
    label: 'Referência contextual',
    type: ReportExportCellType.text,
  ),
];

Map<String, Object?> _statementExportRow(ClientStatementEntry entry) {
  return {
    'entryReference': _clientIdentityPresenter.movementReference(
      entry.operational.entryId,
    ),
    'entryId': entry.operational.entryId,
    'createdAt': entry.operational.createdAt?.toIso8601String(),
    'type': entry.operational.type.name,
    'reason': entry.operational.reason,
    'deltaMinor': entry.financial.delta.amountMinor,
    'currency': entry.financial.delta.currency.code,
    'runningBalanceAfterMinor':
        entry.financial.runningBalanceAfterEntry?.amountMinor,
    'clientId': entry.relational.clientId,
    'clientName': entry.relational.clientName,
    'tripReference':
        entry.audit.referenceLabel ??
        _clientIdentityPresenter.tripReference(entry.relational.tripId),
    'tripId': entry.relational.tripId,
    'driverId': entry.relational.driverId,
    'driverName': entry.relational.driverName,
    'vehicleId': entry.relational.vehicleId,
    'vehicleName': entry.relational.vehicleName,
    'pickupAddress': entry.relational.pickupAddress,
    'destinationAddress': entry.relational.destinationAddress,
    'extensionCycleIndex': entry.relational.extensionCycleIndex,
    'adminId': entry.audit.adminId,
    'adminName': entry.audit.adminName,
    'source': entry.audit.source,
    'referenceLabel': entry.audit.referenceLabel,
  };
}
