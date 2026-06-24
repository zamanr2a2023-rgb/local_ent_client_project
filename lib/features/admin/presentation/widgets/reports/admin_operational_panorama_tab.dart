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
import '../../formatters/operational_report_export_insights_builder.dart';
import '../../formatters/report_export_metadata_builder.dart';
import '../../formatters/report_identity_presenter.dart';
import '../../../../../features/auth/application/providers/auth_domain_providers.dart';
import '../../../../../features/reports/domain/entities/operational_report_group_row.dart';
import '../../../../../features/reports/domain/entities/operational_report_summary.dart';
import '../../../../../features/reports/domain/entities/panorama_mode.dart';
import '../../../../../features/reports/domain/entities/report_debt_filter.dart';
import '../../../../../features/reports/domain/entities/report_export_document.dart';
import '../../../../../features/reports/domain/entities/report_export_format.dart';
import '../../../../../features/reports/domain/entities/trip_explorer_record.dart';
import '../../../../../features/reports/presentation/providers/operational_panorama_provider.dart';
import '../../../../../features/reports/presentation/providers/report_export_controller.dart';
import '../../../../../features/reports/presentation/providers/trip_explorer_controller.dart';
import '../../../../../features/trips/domain/entities/trip_state.dart';
import '../../../../../l10n/app_localizations.dart';
import 'report_workspace_sections.dart';

const ReportIdentityPresenter _reportIdentityPresenter =
    ReportIdentityPresenter();

class AdminOperationalPanoramaTab extends ConsumerStatefulWidget {
  const AdminOperationalPanoramaTab({super.key});

  @override
  ConsumerState<AdminOperationalPanoramaTab> createState() =>
      _AdminOperationalPanoramaTabState();
}

class _AdminOperationalPanoramaTabState
    extends ConsumerState<AdminOperationalPanoramaTab> {
  static const ReportExportMetadataBuilder _metadataBuilder =
      ReportExportMetadataBuilder();
  static const OperationalReportExportInsightsBuilder _insightsBuilder =
      OperationalReportExportInsightsBuilder();

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(
      () => ref.read(tripExplorerControllerProvider.notifier).initialize(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(panoramaModeProvider);
    final state = ref.watch(tripExplorerControllerProvider);
    final panorama = ref.watch(operationalPanoramaViewProvider);
    final exportState = ref.watch(reportExportControllerProvider);

    return ListView(
      key: const PageStorageKey<String>('admin-operational-panorama-tab'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s12,
        AppSpacing.s16,
        AppSpacing.s24,
      ),
      children: [
        _OperationalFiltersCard(
          selectedMode: mode,
          state: state,
          onModeChanged: (nextMode) {
            ref.read(panoramaModeProvider.notifier).state = nextMode;
          },
          onDebtFilterChanged: (value) {
            ref
                .read(tripExplorerControllerProvider.notifier)
                .applyStructuredFilters(
                  dateRange: state.dateRange,
                  exactClientId: state.exactClientId,
                  exactDriverId: state.exactDriverId,
                  exactVehicleId: state.exactVehicleId,
                  clientFilterText: state.clientFilterText,
                  driverFilterText: state.driverFilterText,
                  vehicleFilterText: state.vehicleFilterText,
                  debtFilter: value,
                  tripStatus: state.tripStatus,
                  clearTripStatus: state.tripStatus == null,
                );
          },
          onOpenAdvancedFilters: () => _openFiltersSheet(context, state),
          onReset: () {
            ref.read(panoramaModeProvider.notifier).state = PanoramaMode.detail;
            ref.read(tripExplorerControllerProvider.notifier).resetFilters();
          },
        ),
        const SizedBox(height: AppSpacing.s12),
        ReportContextCard(
          title: 'Panorama Operacional',
          subtitle: _modeLabel(mode),
          lines: _buildContextLines(context, state, mode),
        ),
        if (!state.isDatasetComplete) ...[
          const SizedBox(height: AppSpacing.s12),
          _LimitWarningCard(),
        ],
        const SizedBox(height: AppSpacing.s16),
        ReportPreparedExportPanel(
          description: mode == PanoramaMode.detail
              ? 'Usa os filtros atuais, inclui insights e ${state.visibleRecords.length} viagens filtradas.'
              : 'Usa os filtros atuais, inclui insights, ${panorama.groupRows.length} grupos e detalhe filtrado.',
          isDatasetComplete: state.isDatasetComplete,
          isExporting: exportState.isExporting,
          onExportCsv: () => _export(
            context,
            state: state,
            mode: mode,
            panorama: panorama,
            format: ReportExportFormat.csv,
          ),
          onExportXlsx: () => _export(
            context,
            state: state,
            mode: mode,
            panorama: panorama,
            format: ReportExportFormat.xlsx,
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        ReportKpiStrip(
          items: _buildKpiItems(context, panorama.summary),
        ),
        const SizedBox(height: AppSpacing.s16),
        ReportSectionHeader(
          title: mode == PanoramaMode.detail
              ? 'Tabela analítica por viagem'
              : 'Vista agrupada',
        ),
        const SizedBox(height: AppSpacing.s12),
        if (state.isLoading)
          const _InfoCard(message: 'A carregar panorama operacional...')
        else if (state.failure != null)
          _RetryCard(
            message: 'Não foi possível carregar o panorama operacional.',
            onRetry: () =>
                ref.read(tripExplorerControllerProvider.notifier).load(),
          )
        else if (mode == PanoramaMode.detail && state.visibleRecords.isEmpty)
          const _InfoCard(message: 'Sem viagens para estes filtros.')
        else if (mode != PanoramaMode.detail && panorama.groupRows.isEmpty)
          const _InfoCard(message: 'Sem grupos para estes filtros.')
        else if (mode == PanoramaMode.detail)
          _DetailTable(
            rows: state.visibleRecords,
            onRowSelected: (record) => _showDetailSheet(context, record),
          )
        else
          _GroupedTable(
            mode: mode,
            rows: panorama.groupRows,
            onRowSelected: (row) => _drillIntoGroup(mode, row, state),
          ),
      ],
    );
  }

  Future<void> _openFiltersSheet(
    BuildContext context,
    TripExplorerState state,
  ) async {
    var selectedRange = state.dateRange;
    var clientText = state.clientFilterText;
    var driverText = state.driverFilterText;
    var vehicleText = state.vehicleFilterText;
    var debtFilter = state.debtFilter;
    var tripStatus = state.tripStatus;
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
                    'Filtros estruturados',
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
                        child: Text(l10n.adminOpsFilterWithDebt),
                      ),
                      DropdownMenuItem(
                        value: ReportDebtFilter.withoutDebt,
                        child: Text(l10n.adminOpsFilterWithoutDebt),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => debtFilter = value);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  DropdownButtonFormField<TripState?>(
                    initialValue: tripStatus,
                    decoration: InputDecoration(
                      labelText: l10n.adminReportsTripExplorerStatusLabel,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem<TripState?>(
                        value: null,
                        child: Text(l10n.adminReportsDebtFilterAll),
                      ),
                      ...TripState.values.map(
                        (status) => DropdownMenuItem<TripState?>(
                          value: status,
                          child: Text(
                            _tripStatusLabel(status),
                          ),
                        ),
                      ),
                    ],
                    onChanged: (value) => setState(() => tripStatus = value),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  TextFormField(
                    initialValue: clientText,
                    decoration: InputDecoration(
                      labelText: l10n.adminReportsColumnClient,
                      hintText: l10n.adminReportsTripExplorerClientHint,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (value) => clientText = value,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  TextFormField(
                    initialValue: driverText,
                    decoration: InputDecoration(
                      labelText: l10n.adminStatementDriverColumn,
                      hintText: l10n.adminOpsPanoramaDriverNameHint,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (value) => driverText = value,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  TextFormField(
                    initialValue: vehicleText,
                    decoration: InputDecoration(
                      labelText: l10n.adminReportsColumnVehicle,
                      hintText: l10n.adminOpsPanoramaVehicleHint,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (value) => vehicleText = value,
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
                                .read(tripExplorerControllerProvider.notifier)
                                .applyStructuredFilters(
                                  dateRange: selectedRange,
                                  clearExactClientId: true,
                                  clearExactDriverId: true,
                                  clearExactVehicleId: true,
                                  clientFilterText: clientText,
                                  driverFilterText: driverText,
                                  vehicleFilterText: vehicleText,
                                  debtFilter: debtFilter,
                                  tripStatus: tripStatus,
                                  clearTripStatus: tripStatus == null,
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
    BuildContext context, {
    required TripExplorerState state,
    required PanoramaMode mode,
    required OperationalPanoramaView panorama,
    required ReportExportFormat format,
  }) async {
    if (!state.isDatasetComplete) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'O universo filtrado ainda não está materializado por completo. Refine período e/ou estado para desbloquear a exportação.',
          ),
        ),
      );
      return;
    }
    final document = _buildExportDocument(
      context,
      state: state,
      mode: mode,
      panorama: panorama,
    );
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
        ? 'Não foi possível exportar o panorama operacional.'
        : format == ReportExportFormat.csv
        ? 'CSV exportado com sucesso.'
        : 'XLSX exportado com sucesso.';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    ref.read(reportExportControllerProvider.notifier).clear();
  }

  ReportExportDocument _buildExportDocument(
    BuildContext context, {
    required TripExplorerState state,
    required PanoramaMode mode,
    required OperationalPanoramaView panorama,
  }) {
    final modeLabel = _modeLabel(mode);
    final metadata = _buildMetadata(
      workspace: 'Panorama Operacional',
      mode: modeLabel,
      selectedEntity: _selectedEntityLabel(state),
      dateRange: state.dateRange,
      generatedAt: state.generatedAt ?? DateTime.now(),
      filters: _appliedFilters(state),
      rowCount: mode == PanoramaMode.detail
          ? state.visibleRecords.length
          : panorama.groupRows.length,
      isDatasetComplete: state.isDatasetComplete,
    );
    final filtersApplied = _appliedFilters(state);
    final insightsSections = _insightsBuilder.build(
      summary: panorama.summary,
      groupRows: panorama.groupRows,
      records: state.visibleRecords,
      mode: mode,
      selectedEntity: _selectedEntityLabel(state),
      filtersApplied: filtersApplied.isEmpty
          ? 'Sem filtros adicionais'
          : filtersApplied.join(' | '),
      isDatasetComplete: state.isDatasetComplete,
    );
    if (mode == PanoramaMode.detail) {
      return ReportExportDocument(
        title: 'Panorama Operacional',
        baseFileName: 'panorama-operacional-detalhe',
        metadata: metadata,
        sections: insightsSections,
        columns: _detailExportColumns,
        rows: state.visibleRecords
            .map(_detailExportRow)
            .toList(growable: false),
      );
    }
    return ReportExportDocument(
      title: 'Panorama Operacional',
      baseFileName: 'panorama-operacional-${mode.name}',
      metadata: metadata,
      sections: [
        ...insightsSections,
        ReportExportSection(
          title: 'Dados detalhados',
          columns: _detailExportColumns,
          rows: state.visibleRecords
              .map(_detailExportRow)
              .toList(growable: false),
        ),
      ],
      columns: _groupExportColumns,
      rows: panorama.groupRows.map(_groupExportRow).toList(growable: false),
    );
  }

  List<ReportExportMetadataEntry> _buildMetadata({
    required String workspace,
    required String mode,
    required String selectedEntity,
    required DateTimeRange dateRange,
    required DateTime generatedAt,
    required List<String> filters,
    required int rowCount,
    required bool isDatasetComplete,
  }) {
    final generatedBy =
        ref.read(getCurrentUserEmailProvider)() ??
        ref.read(getCurrentUserIdProvider)() ??
        'unknown';
    final timezone = _timezoneLabel(DateTime.now());
    final reportId = 'reports-${generatedAt.microsecondsSinceEpoch}';
    return _metadataBuilder.build(
      reportId: reportId,
      schemaVersion: 'reports_v2',
      workspace: workspace,
      mode: mode,
      selectedEntity: selectedEntity,
      periodStart: dateRange.start,
      periodEnd: dateRange.end,
      timezone: timezone,
      generatedAt: generatedAt,
      generatedBy: generatedBy,
      filtersApplied: filters.isEmpty
          ? 'Sem filtros adicionais'
          : filters.join(' | '),
      rowCount: rowCount,
      isDatasetComplete: isDatasetComplete,
      disclaimer:
          'Relatório operacional interno. Não constitui fatura, recibo legal nem extrato de payout.',
    );
  }

  void _drillIntoGroup(
    PanoramaMode mode,
    OperationalReportGroupRow row,
    TripExplorerState state,
  ) {
    ref.read(panoramaModeProvider.notifier).state = PanoramaMode.detail;
    switch (mode) {
      case PanoramaMode.client:
        ref
            .read(tripExplorerControllerProvider.notifier)
            .applyStructuredFilters(
              dateRange: state.dateRange,
              exactClientId: row.entityId,
              clearExactDriverId: true,
              clearExactVehicleId: true,
              clientFilterText: '',
              driverFilterText: state.driverFilterText,
              vehicleFilterText: state.vehicleFilterText,
              debtFilter: state.debtFilter,
              tripStatus: state.tripStatus,
              clearTripStatus: state.tripStatus == null,
            );
      case PanoramaMode.driver:
        ref
            .read(tripExplorerControllerProvider.notifier)
            .applyStructuredFilters(
              dateRange: state.dateRange,
              clearExactClientId: true,
              exactDriverId: row.entityId,
              clearExactVehicleId: true,
              clientFilterText: state.clientFilterText,
              driverFilterText: '',
              vehicleFilterText: state.vehicleFilterText,
              debtFilter: state.debtFilter,
              tripStatus: state.tripStatus,
              clearTripStatus: state.tripStatus == null,
            );
      case PanoramaMode.vehicle:
        ref
            .read(tripExplorerControllerProvider.notifier)
            .applyStructuredFilters(
              dateRange: state.dateRange,
              clearExactClientId: true,
              clearExactDriverId: true,
              exactVehicleId: row.entityId,
              clientFilterText: state.clientFilterText,
              driverFilterText: state.driverFilterText,
              vehicleFilterText: '',
              debtFilter: state.debtFilter,
              tripStatus: state.tripStatus,
              clearTripStatus: state.tripStatus == null,
            );
      case PanoramaMode.period:
        final periodStart = row.periodStart ?? state.dateRange.start;
        ref
            .read(tripExplorerControllerProvider.notifier)
            .applyStructuredFilters(
              dateRange: DateTimeRange(
                start: periodStart,
                end: periodStart.add(const Duration(days: 1)),
              ),
              clearExactClientId: true,
              clearExactDriverId: true,
              clearExactVehicleId: true,
              clientFilterText: state.clientFilterText,
              driverFilterText: state.driverFilterText,
              vehicleFilterText: state.vehicleFilterText,
              debtFilter: state.debtFilter,
              tripStatus: state.tripStatus,
              clearTripStatus: state.tripStatus == null,
            );
      case PanoramaMode.detail:
        return;
    }
  }

  Future<void> _showDetailSheet(
    BuildContext context,
    TripExplorerRecord record,
  ) {
    final locale = Localizations.localeOf(context).toString();
    final moneyFormatter = CurrencyFormatter();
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
                _reportIdentityPresenter.tripReference(
                  record.operational.tripId,
                ),
                style: AppTypography.title,
              ),
              const SizedBox(height: AppSpacing.s16),
              _DetailLine(
                label: 'Referência técnica',
                value: _reportIdentityPresenter.technicalId(
                  record.operational.tripId,
                ),
              ),
              _DetailLine(
                label: 'Cliente',
                value: record.relational.clientName,
              ),
              _DetailLine(
                label: 'Motorista',
                value: record.relational.driverName ?? 'Sem motorista',
              ),
              _DetailLine(
                label: 'Viatura',
                value:
                    record.relational.vehiclePlate ??
                    record.relational.vehicleName ??
                    'Sem viatura',
              ),
              _DetailLine(
                label: 'Estado final',
                value: _tripStatusLabel(record.operational.status),
              ),
              _DetailLine(
                label: 'Origem',
                value: record.operational.pickupAddress,
              ),
              _DetailLine(
                label: 'Destino',
                value: record.operational.destinationAddress,
              ),
              _DetailLine(
                label: 'Estimativa',
                value: _formatMoney(
                  record.financial.estimatedTotal,
                  locale,
                  moneyFormatter,
                ),
              ),
              _DetailLine(
                label: 'Total final',
                value: _formatMoney(
                  record.financial.finalCost,
                  locale,
                  moneyFormatter,
                ),
              ),
              _DetailLine(
                label: 'Dívida',
                value: _formatMoney(
                  record.financial.totalDebt,
                  locale,
                  moneyFormatter,
                ),
              ),
              _DetailLine(
                label: 'Tarifa técnica',
                value: record.financial.tariffId ?? 'Sem tarifa',
              ),
              _DetailLine(
                label: 'Suporte',
                value: record.audit.supportStatus ?? 'Sem estado de suporte',
              ),
              _DetailLine(
                label: 'Cancelamento',
                value:
                    '${record.audit.cancellationActor ?? '-'} / ${record.audit.cancellationType?.name ?? '-'} / ${record.audit.cancellationReason ?? '-'}',
              ),
            ],
          ),
        );
      },
    );
  }

  List<ReportKpiItem> _buildKpiItems(
    BuildContext context,
    OperationalReportSummary summary,
  ) {
    final locale = Localizations.localeOf(context).toString();
    final moneyFormatter = CurrencyFormatter();
    return [
      ReportKpiItem(
        label: 'Pedidos',
        value: '${summary.requestedCount}',
        tooltip: 'Total de viagens pedidas no período e filtros ativos.',
      ),
      ReportKpiItem(
        label: 'Concluídas',
        value: '${summary.completedCount}',
        tooltip: 'Viagens cujo estado final ficou concluído.',
      ),
      ReportKpiItem(
        label: 'Canceladas',
        value: '${summary.cancelledCount}',
        tooltip: 'Viagens terminadas em cancelamento no período filtrado.',
      ),
      ReportKpiItem(
        label: 'No-show',
        value: '${summary.noShowCount}',
        tooltip:
            'Viagens marcadas como no-show, quando uma das partes não compareceu.',
      ),
      ReportKpiItem(
        label: 'Km',
        value: summary.totalDistanceKm.toStringAsFixed(1),
        tooltip:
            'Soma da distância registada nas viagens visíveis neste panorama.',
      ),
      ReportKpiItem(
        label: 'Duração',
        value: _formatDuration(summary.totalDuration),
        tooltip:
            'Tempo total acumulado das viagens dentro do período e filtros ativos.',
      ),
      ReportKpiItem(
        label: 'Receita bruta',
        value: moneyFormatter.formatMinor(
          summary.grossTotalMinor,
          locale: locale,
        ),
        tooltip:
            'Total bruto cobrado nas viagens filtradas, antes de qualquer reconciliação adicional.',
      ),
      ReportKpiItem(
        label: 'Dívida',
        value: moneyFormatter.formatMinor(
          summary.totalDebtMinor,
          locale: locale,
        ),
        tooltip:
            'Montante total ainda em aberto nas viagens incluídas neste panorama.',
      ),
    ];
  }

  List<String> _buildContextLines(
    BuildContext context,
    TripExplorerState state,
    PanoramaMode mode,
  ) {
    final locale = Localizations.localeOf(context).toString();
    final dateFormat = DateFormat.yMMMd(locale);
    final timeFormat = DateFormat.Hm(locale);
    final generatedAt = state.generatedAt;
    return [
      'Período: ${dateFormat.format(state.dateRange.start)} — ${dateFormat.format(state.dateRange.end)}',
      'Atualizado: ${generatedAt == null ? 'por gerar' : '${dateFormat.format(generatedAt)} ${timeFormat.format(generatedAt)}'}',
      'Filtros: ${_appliedFilters(state).isEmpty ? 'Sem filtros adicionais' : _appliedFilters(state).join(' | ')}',
      'Fonte: ${_sourceFilters(state).isEmpty ? 'Período' : _sourceFilters(state).join(' | ')}',
      if (_materializedFilters(state).isNotEmpty)
        'Local: ${_materializedFilters(state).join(' | ')}',
      'Estado dos dados: ${_metadataBuilder.sourceState(state.isDatasetComplete)}',
      'Exportação: filtros atuais + insights + detalhe máximo.',
    ];
  }

  List<String> _appliedFilters(TripExplorerState state) {
    final filters = <String>[];
    if (state.exactClientId?.trim().isNotEmpty ?? false) {
      filters.add(
        'cliente exato=${_reportIdentityPresenter.entityReference(state.exactClientId, entityLabel: 'Ref.')}',
      );
    }
    if (state.exactDriverId?.trim().isNotEmpty ?? false) {
      filters.add(
        'motorista exato=${_reportIdentityPresenter.entityReference(state.exactDriverId, entityLabel: 'Ref.')}',
      );
    }
    if (state.exactVehicleId?.trim().isNotEmpty ?? false) {
      filters.add(
        'viatura exata=${_reportIdentityPresenter.entityReference(state.exactVehicleId, entityLabel: 'Ref.')}',
      );
    }
    if (state.clientFilterText.trim().isNotEmpty) {
      filters.add('cliente~${state.clientFilterText.trim()}');
    }
    if (state.driverFilterText.trim().isNotEmpty) {
      filters.add('motorista~${state.driverFilterText.trim()}');
    }
    if (state.vehicleFilterText.trim().isNotEmpty) {
      filters.add('viatura~${state.vehicleFilterText.trim()}');
    }
    if (state.tripStatus != null) {
      filters.add('estado=${state.tripStatus!.name}');
    }
    if (state.debtFilter != ReportDebtFilter.all) {
      filters.add(
        state.debtFilter == ReportDebtFilter.withDebt
            ? 'com dívida'
            : 'sem dívida',
      );
    }
    return filters;
  }

  List<String> _sourceFilters(TripExplorerState state) {
    final filters = <String>[
      'período',
    ];
    if (state.tripStatus != null) {
      filters.add('estado=${_tripStatusLabel(state.tripStatus!)}');
    }
    return filters;
  }

  List<String> _materializedFilters(TripExplorerState state) {
    final filters = <String>[];
    if (state.exactClientId?.trim().isNotEmpty ?? false) {
      filters.add('cliente exato');
    }
    if (state.exactDriverId?.trim().isNotEmpty ?? false) {
      filters.add('motorista exato');
    }
    if (state.exactVehicleId?.trim().isNotEmpty ?? false) {
      filters.add('viatura exata');
    }
    if (state.clientFilterText.trim().isNotEmpty) {
      filters.add('cliente textual');
    }
    if (state.driverFilterText.trim().isNotEmpty) {
      filters.add('motorista textual');
    }
    if (state.vehicleFilterText.trim().isNotEmpty) {
      filters.add('viatura textual');
    }
    if (state.debtFilter != ReportDebtFilter.all) {
      filters.add('dívida');
    }
    return filters;
  }

  String _selectedEntityLabel(TripExplorerState state) {
    if (state.exactClientId?.isNotEmpty ?? false) {
      return _reportIdentityPresenter.entityReference(
        state.exactClientId,
        entityLabel: 'Cliente',
      );
    }
    if (state.exactDriverId?.isNotEmpty ?? false) {
      return _reportIdentityPresenter.entityReference(
        state.exactDriverId,
        entityLabel: 'Motorista',
      );
    }
    if (state.exactVehicleId?.isNotEmpty ?? false) {
      return _reportIdentityPresenter.entityReference(
        state.exactVehicleId,
        entityLabel: 'Viatura',
      );
    }
    return 'Âmbito global';
  }

  String _modeLabel(PanoramaMode mode) {
    return switch (mode) {
      PanoramaMode.detail => 'Detalhe',
      PanoramaMode.client => 'Por Cliente',
      PanoramaMode.driver => 'Por Motorista',
      PanoramaMode.vehicle => 'Por Viatura',
      PanoramaMode.period => 'Por Período',
    };
  }
}

class _ModeSelector extends StatelessWidget {
  const _ModeSelector({
    required this.selectedMode,
    required this.onModeChanged,
  });

  final PanoramaMode selectedMode;
  final ValueChanged<PanoramaMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SegmentedButton<PanoramaMode>(
        showSelectedIcon: false,
        segments: PanoramaMode.values
            .map(
              (mode) => ButtonSegment<PanoramaMode>(
                value: mode,
                label: Text(
                  switch (mode) {
                    PanoramaMode.detail => 'Detalhe',
                    PanoramaMode.client => 'Cliente',
                    PanoramaMode.driver => 'Motorista',
                    PanoramaMode.vehicle => 'Viatura',
                    PanoramaMode.period => 'Período',
                  },
                ),
              ),
            )
            .toList(growable: false),
        selected: {selectedMode},
        onSelectionChanged: (selection) => onModeChanged(selection.first),
      ),
    );
  }
}

class _OperationalFiltersCard extends StatelessWidget {
  const _OperationalFiltersCard({
    required this.selectedMode,
    required this.state,
    required this.onModeChanged,
    required this.onDebtFilterChanged,
    required this.onOpenAdvancedFilters,
    required this.onReset,
  });

  final PanoramaMode selectedMode;
  final TripExplorerState state;
  final ValueChanged<PanoramaMode> onModeChanged;
  final ValueChanged<ReportDebtFilter> onDebtFilterChanged;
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
                  l10n.adminOpsPanoramaViewFiltersTitle,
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
          _ModeSelector(
            selectedMode: selectedMode,
            onModeChanged: onModeChanged,
          ),
          const SizedBox(height: AppSpacing.s12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(l10n.adminReportsDebtFilterAll),
                  selected: state.debtFilter == ReportDebtFilter.all,
                  onSelected: (_) => onDebtFilterChanged(ReportDebtFilter.all),
                ),
                const SizedBox(width: AppSpacing.s8),
                ChoiceChip(
                  label: Text(l10n.adminOpsFilterWithDebt),
                  selected: state.debtFilter == ReportDebtFilter.withDebt,
                  onSelected: (_) =>
                      onDebtFilterChanged(ReportDebtFilter.withDebt),
                ),
                const SizedBox(width: AppSpacing.s8),
                ChoiceChip(
                  label: Text(l10n.adminOpsFilterWithoutDebt),
                  selected: state.debtFilter == ReportDebtFilter.withoutDebt,
                  onSelected: (_) =>
                      onDebtFilterChanged(ReportDebtFilter.withoutDebt),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LimitWarningCard extends StatelessWidget {
  const _LimitWarningCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.warning.withAlpha(24),
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.warning),
      ),
      child: Text(l10n.adminOpsPanoramaLimitWarning),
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

class _DetailTable extends StatelessWidget {
  const _DetailTable({
    required this.rows,
    required this.onRowSelected,
  });

  final List<TripExplorerRecord> rows;
  final ValueChanged<TripExplorerRecord> onRowSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ReportHorizontalTableViewport(
      scrollKey: const PageStorageKey<String>(
        'admin-operational-panorama-detail-scroll',
      ),
      minTableWidth: 1320,
      child: PaginatedDataTable(
        key: const PageStorageKey<String>(
          'admin-operational-panorama-detail-table',
        ),
        header: Text(l10n.adminOpsPanoramaTripsHeader),
        rowsPerPage: 10,
        columns: [
          DataColumn(label: Text(l10n.adminOpsPanoramaReferenceColumn)),
          DataColumn(label: Text(l10n.adminOpsPanoramaClientColumn)),
          DataColumn(label: Text(l10n.adminOpsPanoramaDriverColumn)),
          DataColumn(label: Text(l10n.adminOpsPanoramaVehicleColumn)),
          DataColumn(label: Text(l10n.adminOpsPanoramaStatusColumn)),
          DataColumn(label: Text(l10n.adminOpsPanoramaRequestColumn)),
          DataColumn(label: Text(l10n.adminOpsPanoramaEndColumn)),
          DataColumn(label: Text(l10n.adminOpsPanoramaKmColumn)),
          DataColumn(label: Text(l10n.adminOpsPanoramaDurationColumn)),
          DataColumn(label: Text(l10n.adminOpsPanoramaTotalColumn)),
          DataColumn(label: Text(l10n.adminOpsPanoramaDebtColumn)),
        ],
        source: _TripRowsDataSource(
          rows: rows,
          context: context,
          onRowSelected: onRowSelected,
        ),
      ),
    );
  }
}

class _GroupedTable extends StatelessWidget {
  const _GroupedTable({
    required this.mode,
    required this.rows,
    required this.onRowSelected,
  });

  final PanoramaMode mode;
  final List<OperationalReportGroupRow> rows;
  final ValueChanged<OperationalReportGroupRow> onRowSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ReportHorizontalTableViewport(
      scrollKey: PageStorageKey<String>(
        'admin-operational-panorama-group-scroll-${mode.name}',
      ),
      minTableWidth: 1080,
      child: PaginatedDataTable(
        key: PageStorageKey<String>(
          'admin-operational-panorama-group-table-${mode.name}',
        ),
        header: Text(l10n.adminOpsPanoramaGroupingLabel(mode.name)),
        rowsPerPage: 10,
        columns: [
          DataColumn(label: Text(l10n.adminOpsPanoramaGroupColumn)),
          DataColumn(label: Text(l10n.adminOpsPanoramaRequestsColumn)),
          DataColumn(label: Text(l10n.adminOpsPanoramaCompletedColumn)),
          DataColumn(label: Text(l10n.adminOpsPanoramaCancelledColumn)),
          DataColumn(label: Text(l10n.adminOpsPanoramaNoShowColumn)),
          DataColumn(label: Text(l10n.adminOpsPanoramaKmColumn)),
          DataColumn(label: Text(l10n.adminOpsPanoramaDurationColumn)),
          DataColumn(label: Text(l10n.adminOpsPanoramaGrossColumn)),
          DataColumn(label: Text(l10n.adminOpsPanoramaDebtColumn)),
        ],
        source: _GroupedRowsDataSource(
          rows: rows,
          context: context,
          onRowSelected: onRowSelected,
        ),
      ),
    );
  }
}

class _TripRowsDataSource extends DataTableSource {
  _TripRowsDataSource({
    required this.rows,
    required this.context,
    required this.onRowSelected,
  });

  final List<TripExplorerRecord> rows;
  final BuildContext context;
  final ValueChanged<TripExplorerRecord> onRowSelected;
  final CurrencyFormatter _currencyFormatter = CurrencyFormatter();

  @override
  DataRow? getRow(int index) {
    if (index >= rows.length) {
      return null;
    }
    final record = rows[index];
    final locale = Localizations.localeOf(context).toString();
    return DataRow.byIndex(
      index: index,
      onSelectChanged: (_) => onRowSelected(record),
      cells: [
        DataCell(
          Text(
            _reportIdentityPresenter.tripReference(record.operational.tripId),
          ),
        ),
        DataCell(Text(record.relational.clientName)),
        DataCell(Text(record.relational.driverName ?? 'Sem motorista')),
        DataCell(
          Text(
            record.relational.vehiclePlate ??
                record.relational.vehicleName ??
                'Sem viatura',
          ),
        ),
        DataCell(
          Text(
            _tripStatusLabel(record.operational.status),
          ),
        ),
        DataCell(Text(_formatDateTime(record.operational.requestedAt, locale))),
        DataCell(Text(_formatDateTime(record.operational.completedAt, locale))),
        DataCell(Text(record.operational.distanceKm.toStringAsFixed(1))),
        DataCell(Text(_formatDuration(record.operational.totalDuration))),
        DataCell(
          Text(
            _formatMoney(
              record.financial.finalCost,
              locale,
              _currencyFormatter,
            ),
          ),
        ),
        DataCell(
          Text(
            _formatMoney(
              record.financial.totalDebt,
              locale,
              _currencyFormatter,
            ),
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => rows.length;

  @override
  int get selectedRowCount => 0;
}

class _GroupedRowsDataSource extends DataTableSource {
  _GroupedRowsDataSource({
    required this.rows,
    required this.context,
    required this.onRowSelected,
  });

  final List<OperationalReportGroupRow> rows;
  final BuildContext context;
  final ValueChanged<OperationalReportGroupRow> onRowSelected;
  final CurrencyFormatter _currencyFormatter = CurrencyFormatter();

  @override
  DataRow? getRow(int index) {
    if (index >= rows.length) {
      return null;
    }
    final row = rows[index];
    final locale = Localizations.localeOf(context).toString();
    return DataRow.byIndex(
      index: index,
      onSelectChanged: (_) => onRowSelected(row),
      cells: [
        DataCell(Text(row.label)),
        DataCell(Text('${row.summary.requestedCount}')),
        DataCell(Text('${row.summary.completedCount}')),
        DataCell(Text('${row.summary.cancelledCount}')),
        DataCell(Text('${row.summary.noShowCount}')),
        DataCell(Text(row.summary.totalDistanceKm.toStringAsFixed(1))),
        DataCell(Text(_formatDuration(row.summary.totalDuration))),
        DataCell(
          Text(
            _currencyFormatter.formatMinor(
              row.summary.grossTotalMinor,
              locale: locale,
            ),
          ),
        ),
        DataCell(
          Text(
            _currencyFormatter.formatMinor(
              row.summary.totalDebtMinor,
              locale: locale,
            ),
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => rows.length;

  @override
  int get selectedRowCount => 0;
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

String _formatDateTime(DateTime? value, String locale) {
  if (value == null) {
    return '—';
  }
  return DateFormat.yMd(locale).add_Hm().format(value);
}

String _formatDuration(Duration value) {
  final hours = value.inHours;
  final minutes = value.inMinutes.remainder(60);
  if (hours > 0) {
    return '${hours}h ${minutes}m';
  }
  return '${value.inMinutes}m';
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

String _tripStatusLabel(TripState state) {
  return switch (state) {
    TripState.requested => 'Pedido',
    TripState.driverAssignedWaitingAcceptance => 'A aguardar aceitação',
    TripState.driverAccepted => 'Aceite',
    TripState.driverDeclined => 'Recusado',
    TripState.noDriversAvailable => 'Sem motoristas',
    TripState.driverEnRoute => 'A caminho',
    TripState.driverArrived => 'Chegou ao pickup',
    TripState.inTrip => 'Em viagem',
    TripState.arrivedDestination => 'Chegada ao destino',
    TripState.extensionWindow => 'Janela de extensão',
    TripState.completed => 'Concluída',
    TripState.chargeApplied => 'Cobrança aplicada',
    TripState.cancelledByClient => 'Cancelada pelo cliente',
    TripState.cancelledByDriver => 'Cancelada pelo motorista',
    TripState.noShow => 'No-show',
  };
}

String _timezoneLabel(DateTime value) {
  final offset = value.timeZoneOffset;
  final sign = offset.isNegative ? '-' : '+';
  final hours = offset.inHours.abs().toString().padLeft(2, '0');
  final minutes = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
  return '${value.timeZoneName} ($sign$hours:$minutes)';
}

ShareAnchorBounds? _buildShareAnchorBounds(BuildContext context) {
  final renderObject = context.findRenderObject();
  if (renderObject is! RenderBox || !renderObject.hasSize) {
    developer.log(
      'Share anchor indisponível para exportação.',
      name: 'AdminOperationalPanoramaTab',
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

const List<ReportExportColumn> _detailExportColumns = [
  ReportExportColumn(
    key: 'tripReference',
    label: 'Referência',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'tripId',
    label: 'ID técnico da viagem',
    type: ReportExportCellType.text,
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
    key: 'vehiclePlate',
    label: 'Matrícula',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'status',
    label: 'Estado',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'requestedAt',
    label: 'Pedido em',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'driverAssignedAt',
    label: 'Motorista atribuído em',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'acceptedAt',
    label: 'Aceite em',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'arrivedAt',
    label: 'Chegada à recolha em',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'startedAt',
    label: 'Início da viagem em',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'arrivedDestinationAt',
    label: 'Chegada ao destino em',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'completedAt',
    label: 'Concluída em',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'cancelledAt',
    label: 'Cancelada em',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'pickupAddress',
    label: 'Morada de recolha',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'pickupLat',
    label: 'Latitude da recolha',
    type: ReportExportCellType.decimal,
  ),
  ReportExportColumn(
    key: 'pickupLng',
    label: 'Longitude da recolha',
    type: ReportExportCellType.decimal,
  ),
  ReportExportColumn(
    key: 'destinationAddress',
    label: 'Morada do destino',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'destinationLat',
    label: 'Latitude do destino',
    type: ReportExportCellType.decimal,
  ),
  ReportExportColumn(
    key: 'destinationLng',
    label: 'Longitude do destino',
    type: ReportExportCellType.decimal,
  ),
  ReportExportColumn(
    key: 'distanceKm',
    label: 'Distância (km)',
    type: ReportExportCellType.decimal,
  ),
  ReportExportColumn(
    key: 'durationSeconds',
    label: 'Duração (segundos)',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'waitSeconds',
    label: 'Espera (segundos)',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'estimatedTotalMinor',
    label: 'Estimativa (minor)',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'finalCostMinor',
    label: 'Total final (minor)',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'estimateDeltaMinor',
    label: 'Desvio estimativa-final (minor)',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'totalDebtMinor',
    label: 'Dívida (minor)',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'baseMinor',
    label: 'Base (minor)',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'distanceChargeMinor',
    label: 'Distância (minor)',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'waitChargeMinor',
    label: 'Espera (minor)',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'penaltiesMinor',
    label: 'Penalizações (minor)',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'surchargeMinor',
    label: 'Ajuste manual (minor)',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'subtotalMinor',
    label: 'Subtotal (minor)',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'discountMinor',
    label: 'Desconto (minor)',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'multiplier',
    label: 'multiplier',
    type: ReportExportCellType.decimal,
  ),
  ReportExportColumn(
    key: 'multiplierChargeMinor',
    label: 'Impacto do multiplicador (minor)',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'cancellationFeeMinor',
    label: 'Taxa de cancelamento (minor)',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'paymentStatus',
    label: 'Estado do pagamento',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'supportStatus',
    label: 'Estado de suporte',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'supportNote',
    label: 'Nota de suporte',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'supportUpdatedBy',
    label: 'Suporte atualizado por',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'supportUpdatedAt',
    label: 'Suporte atualizado em',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'unfulfilledReason',
    label: 'Motivo operacional não concretizado',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'manualSurchargeFlow',
    label: 'Tem ajuste manual',
    type: ReportExportCellType.boolean,
  ),
  ReportExportColumn(
    key: 'manualSurchargeReason',
    label: 'Motivo do ajuste manual',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'cancellationActor',
    label: 'Ator do cancelamento',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'cancellationType',
    label: 'Tipo de cancelamento',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'cancellationReason',
    label: 'Motivo do cancelamento',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'appliedMultiplierId',
    label: 'Multiplicador aplicado',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'pricingSchemaVersion',
    label: 'Versão de pricing',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'transportMultiplier',
    label: 'Multiplicador do transporte',
    type: ReportExportCellType.decimal,
  ),
  ReportExportColumn(
    key: 'timeRangeMultiplier',
    label: 'Multiplicador horário',
    type: ReportExportCellType.decimal,
  ),
  ReportExportColumn(
    key: 'holidayMultiplier',
    label: 'Multiplicador feriado',
    type: ReportExportCellType.decimal,
  ),
  ReportExportColumn(
    key: 'tariffId',
    label: 'Tarifário',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'tariffUpdatedAt',
    label: 'Tarifário atualizado em',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'pricingScheduleId',
    label: 'Agenda de pricing',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'specialDayId',
    label: 'Dia especial',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'evaluationTimestamp',
    label: 'Pricing avaliado em',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'evaluationTimeZone',
    label: 'Fuso horário do pricing',
    type: ReportExportCellType.text,
  ),
];

const List<ReportExportColumn> _groupExportColumns = [
  ReportExportColumn(
    key: 'groupKey',
    label: 'Chave do grupo',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'label',
    label: 'Grupo',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'entityId',
    label: 'ID técnico da entidade',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'periodStart',
    label: 'Início do período',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'requestedCount',
    label: 'Pedidos',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'completedCount',
    label: 'Concluídas',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'cancelledCount',
    label: 'Canceladas',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'noShowCount',
    label: 'No-show',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'completionRate',
    label: 'Taxa de conclusão',
    type: ReportExportCellType.decimal,
  ),
  ReportExportColumn(
    key: 'cancellationRate',
    label: 'Taxa de cancelamento',
    type: ReportExportCellType.decimal,
  ),
  ReportExportColumn(
    key: 'distanceKm',
    label: 'Distância (km)',
    type: ReportExportCellType.decimal,
  ),
  ReportExportColumn(
    key: 'durationSeconds',
    label: 'Duração (segundos)',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'grossTotalMinor',
    label: 'Receita bruta (minor)',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'totalDebtMinor',
    label: 'Dívida (minor)',
    type: ReportExportCellType.integer,
  ),
];

Map<String, Object?> _detailExportRow(TripExplorerRecord record) {
  final estimatedMinor = record.financial.estimatedTotal?.amountMinor;
  final finalMinor = record.financial.finalCost?.amountMinor;
  return {
    'tripReference': _reportIdentityPresenter.tripReference(
      record.operational.tripId,
    ),
    'tripId': record.operational.tripId,
    'clientId': record.relational.clientId,
    'clientName': record.relational.clientName,
    'driverId': record.relational.driverId,
    'driverName': record.relational.driverName,
    'vehicleId': record.relational.vehicleId,
    'vehicleName': record.relational.vehicleName,
    'vehiclePlate': record.relational.vehiclePlate,
    'status': record.operational.status.name,
    'requestedAt': record.operational.requestedAt?.toIso8601String(),
    'driverAssignedAt': record.operational.driverAssignedAt?.toIso8601String(),
    'acceptedAt': record.operational.acceptedAt?.toIso8601String(),
    'arrivedAt': record.operational.driverArrivedAt?.toIso8601String(),
    'startedAt': record.operational.startedAt?.toIso8601String(),
    'arrivedDestinationAt': record.operational.arrivedDestinationAt
        ?.toIso8601String(),
    'completedAt': record.operational.completedAt?.toIso8601String(),
    'cancelledAt': record.operational.cancelledAt?.toIso8601String(),
    'pickupAddress': record.operational.pickupAddress,
    'pickupLat': record.operational.pickupLatitude,
    'pickupLng': record.operational.pickupLongitude,
    'destinationAddress': record.operational.destinationAddress,
    'destinationLat': record.operational.destinationLatitude,
    'destinationLng': record.operational.destinationLongitude,
    'distanceKm': record.operational.distanceKm,
    'durationSeconds': record.operational.totalDuration.inSeconds,
    'waitSeconds': record.operational.waitDuration.inSeconds,
    'estimatedTotalMinor': estimatedMinor,
    'finalCostMinor': finalMinor,
    'estimateDeltaMinor': estimatedMinor == null || finalMinor == null
        ? null
        : finalMinor - estimatedMinor,
    'totalDebtMinor': record.financial.totalDebt?.amountMinor,
    'baseMinor': record.financial.baseFare?.amountMinor,
    'distanceChargeMinor': record.financial.distanceCharge?.amountMinor,
    'waitChargeMinor': record.financial.waitCharge?.amountMinor,
    'penaltiesMinor': record.financial.penalties?.amountMinor,
    'surchargeMinor': record.financial.surcharge?.amountMinor,
    'subtotalMinor': record.financial.subtotal?.amountMinor,
    'discountMinor': record.financial.discount?.amountMinor,
    'multiplier': record.financial.multiplier,
    'multiplierChargeMinor': record.financial.multiplierCharge?.amountMinor,
    'cancellationFeeMinor': record.financial.cancellationFee?.amountMinor,
    'paymentStatus': record.financial.paymentStatus.name,
    'supportStatus': record.audit.supportStatus,
    'supportNote': record.audit.supportNote,
    'supportUpdatedBy': record.audit.supportUpdatedBy,
    'supportUpdatedAt': record.audit.supportUpdatedAt?.toIso8601String(),
    'unfulfilledReason': record.audit.unfulfilledReason,
    'manualSurchargeFlow': record.audit.hasManualSurchargeFlow,
    'manualSurchargeReason': record.audit.manualSurchargeReason,
    'cancellationActor': record.audit.cancellationActor,
    'cancellationType': record.audit.cancellationType?.name,
    'cancellationReason': record.audit.cancellationReason,
    'appliedMultiplierId': record.financial.appliedMultiplierId,
    'pricingSchemaVersion': record.financial.pricingSchemaVersion,
    'transportMultiplier': record.financial.transportMultiplier,
    'timeRangeMultiplier': record.financial.timeRangeMultiplier,
    'holidayMultiplier': record.financial.holidayMultiplier,
    'tariffId': record.financial.tariffId,
    'tariffUpdatedAt': record.financial.tariffUpdatedAt?.toIso8601String(),
    'pricingScheduleId': record.financial.pricingScheduleId,
    'specialDayId': record.financial.specialDayId,
    'evaluationTimestamp': record.financial.evaluationTimestamp
        ?.toIso8601String(),
    'evaluationTimeZone': record.financial.evaluationTimeZone,
  };
}

Map<String, Object?> _groupExportRow(OperationalReportGroupRow row) {
  return {
    'groupKey': row.groupKey,
    'label': row.label,
    'entityId': row.entityId,
    'periodStart': row.periodStart?.toIso8601String(),
    'requestedCount': row.summary.requestedCount,
    'completedCount': row.summary.completedCount,
    'cancelledCount': row.summary.cancelledCount,
    'noShowCount': row.summary.noShowCount,
    'completionRate': row.summary.completionRate,
    'cancellationRate': row.summary.cancellationRate,
    'distanceKm': row.summary.totalDistanceKm,
    'durationSeconds': row.summary.totalDuration.inSeconds,
    'grossTotalMinor': row.summary.grossTotalMinor,
    'totalDebtMinor': row.summary.totalDebtMinor,
  };
}
