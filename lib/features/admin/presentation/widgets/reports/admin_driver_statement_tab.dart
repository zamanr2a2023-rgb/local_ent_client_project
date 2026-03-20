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
import '../../../../../features/admin/presentation/providers/admin_driver_users_provider.dart';
import '../../../../../features/auth/application/providers/auth_domain_providers.dart';
import '../../../../../features/reports/domain/entities/driver_statement_entry.dart';
import '../../../../../features/reports/domain/entities/driver_statement_summary.dart';
import '../../../../../features/reports/domain/entities/report_export_document.dart';
import '../../../../../features/reports/domain/entities/report_export_format.dart';
import '../../../../../features/reports/presentation/providers/driver_statement_controller.dart';
import '../../../../../features/reports/presentation/providers/report_export_controller.dart';
import '../../../../../features/trips/domain/entities/trip_state.dart';
import '../../../domain/entities/admin_user.dart';
import 'report_workspace_sections.dart';

class AdminDriverStatementTab extends ConsumerWidget {
  const AdminDriverStatementTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(driverStatementControllerProvider);
    final exportState = ref.watch(reportExportControllerProvider);

    return ListView(
      key: const PageStorageKey<String>('admin-driver-statement-tab'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s24,
        AppSpacing.s12,
        AppSpacing.s24,
        AppSpacing.s24,
      ),
      children: [
        _SelectedDriverHeader(
          selectedDriverName: state.selectedDriverName,
          onChooseDriver: () => _openDriverPicker(context, ref),
          onClearDriver: state.hasSelectedDriver
              ? () => ref
                    .read(driverStatementControllerProvider.notifier)
                    .clearSelectedDriver()
              : null,
        ),
        const SizedBox(height: AppSpacing.s16),
        _DriverStatementFiltersCard(
          onOpenFilters: () => _openFiltersSheet(context, ref, state),
          onReset: () => ref
              .read(driverStatementControllerProvider.notifier)
              .resetFilters(),
        ),
        const SizedBox(height: AppSpacing.s16),
        ReportContextCard(
          title: 'Extrato do Motorista',
          subtitle: state.selectedDriverName ?? 'Selecione um motorista',
          lines: _buildContextLines(context, state),
        ),
        if (!state.isDatasetComplete) ...[
          const SizedBox(height: AppSpacing.s12),
          const _WarningCard(
            message:
                'O extrato ultrapassa 5000 viagens. Refine os filtros antes de exportar.',
          ),
        ],
        const SizedBox(height: AppSpacing.s16),
        if (state.summary != null)
          ReportKpiStrip(items: _buildKpiItems(context, state.summary!)),
        const SizedBox(height: AppSpacing.s16),
        Row(
          children: [
            Expanded(
              child: Text('Viagens do motorista', style: AppTypography.title),
            ),
            ReportExportActions(
              isExporting: exportState.isExporting,
              onExportCsv: state.hasSelectedDriver
                  ? () => _export(context, ref, state, ReportExportFormat.csv)
                  : null,
              onExportXlsx: state.hasSelectedDriver
                  ? () => _export(context, ref, state, ReportExportFormat.xlsx)
                  : null,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        if (!state.hasSelectedDriver)
          const _InfoCard(
            message: 'Escolha um motorista para carregar o extrato.',
          )
        else if (state.isLoading)
          const _InfoCard(message: 'A carregar extrato do motorista...')
        else if (state.failure != null)
          _RetryCard(
            message: 'Não foi possível carregar o extrato do motorista.',
            onRetry: () =>
                ref.read(driverStatementControllerProvider.notifier).load(),
          )
        else if (state.entries.isEmpty)
          const _InfoCard(message: 'Sem viagens para estes filtros.')
        else
          _DriverStatementTable(
            entries: state.entries,
            onRowSelected: (entry) => _showEntrySheet(context, entry),
          ),
      ],
    );
  }

  Future<void> _openDriverPicker(BuildContext context, WidgetRef ref) async {
    final selected = await showModalBottomSheet<AdminUser>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const _DriverPickerSheet(),
    );
    if (selected == null || !context.mounted) {
      return;
    }
    await ref
        .read(driverStatementControllerProvider.notifier)
        .selectDriver(
          driverId: selected.id,
          driverName: selected.name,
        );
  }

  Future<void> _openFiltersSheet(
    BuildContext context,
    WidgetRef ref,
    DriverStatementState state,
  ) async {
    var selectedRange = state.dateRange;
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
                  Text('Filtros estruturados', style: AppTypography.title),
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
                  const SizedBox(height: AppSpacing.s16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            ref
                                .read(
                                  driverStatementControllerProvider.notifier,
                                )
                                .applyFilters(dateRange: selectedRange);
                          },
                          child: const Text('Aplicar'),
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
    WidgetRef ref,
    DriverStatementState state,
    ReportExportFormat format,
  ) async {
    if (!state.isDatasetComplete) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'O extrato excede 5000 viagens. Refine os filtros antes de exportar.',
          ),
        ),
      );
      return;
    }
    final document = _buildExportDocument(ref, state);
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
        ? 'Não foi possível exportar o extrato do motorista.'
        : format == ReportExportFormat.csv
        ? 'CSV exportado com sucesso.'
        : 'XLSX exportado com sucesso.';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    ref.read(reportExportControllerProvider.notifier).clear();
  }

  ReportExportDocument _buildExportDocument(
    WidgetRef ref,
    DriverStatementState state,
  ) {
    final generatedAt = state.generatedAt ?? DateTime.now();
    final generatedBy =
        ref.read(getCurrentUserEmailProvider)() ??
        ref.read(getCurrentUserIdProvider)() ??
        'unknown';
    return ReportExportDocument(
      title: 'Extrato do Motorista',
      baseFileName: 'extrato-motorista',
      metadata: [
        ReportExportMetadataEntry(
          label: 'reportId',
          value: 'driver-statement-${generatedAt.microsecondsSinceEpoch}',
        ),
        const ReportExportMetadataEntry(
          label: 'schemaVersion',
          value: 'reports_v2',
        ),
        const ReportExportMetadataEntry(
          label: 'workspace',
          value: 'Extrato do Motorista',
        ),
        const ReportExportMetadataEntry(
          label: 'mode',
          value: 'gross_trips_based',
        ),
        ReportExportMetadataEntry(
          label: 'selectedEntity',
          value:
              '${state.selectedDriverName ?? '-'} (${state.selectedDriverId ?? '-'})',
        ),
        ReportExportMetadataEntry(
          label: 'period',
          value:
              '${state.dateRange.start.toIso8601String()} -> ${state.dateRange.end.toIso8601String()}',
        ),
        ReportExportMetadataEntry(
          label: 'timezone',
          value: _timezoneLabel(DateTime.now()),
        ),
        ReportExportMetadataEntry(
          label: 'generatedAt',
          value: generatedAt.toIso8601String(),
        ),
        ReportExportMetadataEntry(label: 'generatedBy', value: generatedBy),
        const ReportExportMetadataEntry(
          label: 'filtersApplied',
          value: 'Sem filtros adicionais',
        ),
        ReportExportMetadataEntry(
          label: 'rowCount',
          value: '${state.entries.length}',
        ),
        ReportExportMetadataEntry(
          label: 'sourceState',
          value: state.isDatasetComplete ? 'live <= 5000 linhas' : 'truncado',
        ),
        const ReportExportMetadataEntry(
          label: 'disclaimer',
          value:
              'Relatório operacional bruto. Não constitui payout, comissão nem liquidação ao motorista.',
        ),
      ],
      columns: _driverExportColumns,
      rows: state.entries.map(_driverExportRow).toList(growable: false),
    );
  }

  Future<void> _showEntrySheet(
    BuildContext context,
    DriverStatementEntry entry,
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
              Text(entry.tripId, style: AppTypography.title),
              const SizedBox(height: AppSpacing.s16),
              _DetailLine(label: 'Cliente', value: entry.clientName),
              _DetailLine(
                label: 'Viatura',
                value: entry.vehiclePlate ?? entry.vehicleName ?? '—',
              ),
              _DetailLine(
                label: 'Estado',
                value: _tripStatusLabel(entry.status),
              ),
              _DetailLine(label: 'Origem', value: entry.pickupAddress),
              _DetailLine(label: 'Destino', value: entry.destinationAddress),
              _DetailLine(
                label: 'Total',
                value: _formatMoney(entry.finalCost, locale, formatter),
              ),
              _DetailLine(
                label: 'Dívida',
                value: _formatMoney(entry.totalDebt, locale, formatter),
              ),
            ],
          ),
        );
      },
    );
  }

  List<String> _buildContextLines(
    BuildContext context,
    DriverStatementState state,
  ) {
    final locale = Localizations.localeOf(context).toString();
    final dateFormat = DateFormat.yMMMd(locale);
    return [
      'Período: ${dateFormat.format(state.dateRange.start)} — ${dateFormat.format(state.dateRange.end)}',
      'Timezone: ${_timezoneLabel(DateTime.now())}',
      'Gerado em: ${state.generatedAt?.toIso8601String() ?? 'por gerar'}',
      'Âmbito: operacional bruto por viagem',
      'Estado dos dados: ${state.isDatasetComplete ? 'live completo' : 'live acima do teto de exportação'}',
    ];
  }

  List<ReportKpiItem> _buildKpiItems(
    BuildContext context,
    DriverStatementSummary summary,
  ) {
    final locale = Localizations.localeOf(context).toString();
    final formatter = CurrencyFormatter();
    return [
      ReportKpiItem(label: 'Atribuídas', value: '${summary.assignedCount}'),
      ReportKpiItem(label: 'Aceites', value: '${summary.acceptedCount}'),
      ReportKpiItem(label: 'Concluídas', value: '${summary.completedCount}'),
      ReportKpiItem(
        label: 'Canceladas após aceitação',
        value: '${summary.cancelledAfterAcceptanceCount}',
      ),
      ReportKpiItem(
        label: 'Km',
        value: summary.totalDistanceKm.toStringAsFixed(1),
      ),
      ReportKpiItem(
        label: 'Duração',
        value: _formatDuration(summary.totalDuration),
      ),
      ReportKpiItem(
        label: 'Bruto',
        value: formatter.formatMinor(summary.grossTotalMinor, locale: locale),
      ),
      ReportKpiItem(
        label: 'Dívida',
        value: formatter.formatMinor(summary.totalDebtMinor, locale: locale),
      ),
    ];
  }
}

class _SelectedDriverHeader extends StatelessWidget {
  const _SelectedDriverHeader({
    required this.selectedDriverName,
    required this.onChooseDriver,
    required this.onClearDriver,
  });

  final String? selectedDriverName;
  final VoidCallback onChooseDriver;
  final VoidCallback? onClearDriver;

  @override
  Widget build(BuildContext context) {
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
                Text('Motorista selecionado', style: AppTypography.caption),
                const SizedBox(height: AppSpacing.s6),
                Text(
                  selectedDriverName ?? 'Nenhum motorista selecionado',
                  style: AppTypography.title,
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: onChooseDriver,
            child: const Text('Escolher motorista'),
          ),
          if (onClearDriver != null) ...[
            const SizedBox(width: AppSpacing.s8),
            IconButton(
              onPressed: onClearDriver,
              icon: const Icon(Icons.close),
            ),
          ],
        ],
      ),
    );
  }
}

class _DriverStatementFiltersCard extends StatelessWidget {
  const _DriverStatementFiltersCard({
    required this.onOpenFilters,
    required this.onReset,
  });

  final VoidCallback onOpenFilters;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Wrap(
        spacing: AppSpacing.s8,
        runSpacing: AppSpacing.s8,
        children: [
          OutlinedButton.icon(
            onPressed: onOpenFilters,
            icon: const Icon(Icons.tune),
            label: const Text('Mais filtros'),
          ),
          TextButton.icon(
            onPressed: onReset,
            icon: const Icon(Icons.restart_alt),
            label: const Text('Limpar'),
          ),
        ],
      ),
    );
  }
}

class _DriverStatementTable extends StatelessWidget {
  const _DriverStatementTable({
    required this.entries,
    required this.onRowSelected,
  });

  final List<DriverStatementEntry> entries;
  final ValueChanged<DriverStatementEntry> onRowSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: PaginatedDataTable(
        header: const Text('Extrato do motorista'),
        rowsPerPage: 10,
        columns: const [
          DataColumn(label: Text('Trip')),
          DataColumn(label: Text('Pedido')),
          DataColumn(label: Text('Cliente')),
          DataColumn(label: Text('Viatura')),
          DataColumn(label: Text('Estado')),
          DataColumn(label: Text('Km')),
          DataColumn(label: Text('Duração')),
          DataColumn(label: Text('Bruto')),
          DataColumn(label: Text('Dívida')),
        ],
        source: _DriverRowsDataSource(
          context: context,
          entries: entries,
          onRowSelected: onRowSelected,
        ),
      ),
    );
  }
}

class _DriverRowsDataSource extends DataTableSource {
  _DriverRowsDataSource({
    required this.context,
    required this.entries,
    required this.onRowSelected,
  });

  final BuildContext context;
  final List<DriverStatementEntry> entries;
  final ValueChanged<DriverStatementEntry> onRowSelected;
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
        DataCell(Text(entry.tripId)),
        DataCell(Text(_formatDateTime(entry.requestedAt, locale))),
        DataCell(Text(entry.clientName)),
        DataCell(Text(entry.vehiclePlate ?? entry.vehicleName ?? '—')),
        DataCell(Text(_tripStatusLabel(entry.status))),
        DataCell(Text(entry.distanceKm.toStringAsFixed(1))),
        DataCell(Text(_formatDuration(entry.duration))),
        DataCell(Text(_formatMoney(entry.finalCost, locale, _formatter))),
        DataCell(Text(_formatMoney(entry.totalDebt, locale, _formatter))),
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

class _DriverPickerSheet extends ConsumerStatefulWidget {
  const _DriverPickerSheet();

  @override
  ConsumerState<_DriverPickerSheet> createState() => _DriverPickerSheetState();
}

class _DriverPickerSheetState extends ConsumerState<_DriverPickerSheet> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final driversAsync = ref.watch(adminDriverUsersProvider);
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
            decoration: const InputDecoration(
              hintText: 'Pesquisar motorista',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: AppSpacing.s16),
          Flexible(
            child: driversAsync.when(
              data: (drivers) {
                final filtered = drivers
                    .where((driver) {
                      final needle = _query.trim().toLowerCase();
                      if (needle.isEmpty) {
                        return true;
                      }
                      return driver.name.toLowerCase().contains(needle) ||
                          driver.id.toLowerCase().contains(needle);
                    })
                    .toList(growable: false);
                if (filtered.isEmpty) {
                  return const Center(
                    child: Text('Nenhum motorista encontrado.'),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final driver = filtered[index];
                    return ListTile(
                      title: Text(driver.name),
                      subtitle: Text(driver.id),
                      onTap: () => Navigator.of(context).pop(driver),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => const Center(
                child: Text('Não foi possível carregar motoristas.'),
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
            child: const Text('Tentar novamente'),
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
      name: 'AdminDriverStatementTab',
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

const List<ReportExportColumn> _driverExportColumns = [
  ReportExportColumn(
    key: 'tripId',
    label: 'tripId',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'requestedAt',
    label: 'requestedAt',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'acceptedAt',
    label: 'acceptedAt',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'arrivedAt',
    label: 'arrivedAt',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'completedAt',
    label: 'completedAt',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'clientName',
    label: 'clientName',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'vehicleName',
    label: 'vehicleName',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'vehiclePlate',
    label: 'vehiclePlate',
    type: ReportExportCellType.text,
  ),
  ReportExportColumn(
    key: 'status',
    label: 'status',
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
    key: 'distanceKm',
    label: 'distanceKm',
    type: ReportExportCellType.decimal,
  ),
  ReportExportColumn(
    key: 'durationSeconds',
    label: 'durationSeconds',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'finalCostMinor',
    label: 'finalCostMinor',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'totalDebtMinor',
    label: 'totalDebtMinor',
    type: ReportExportCellType.integer,
  ),
  ReportExportColumn(
    key: 'paymentStatus',
    label: 'paymentStatus',
    type: ReportExportCellType.text,
  ),
];

Map<String, Object?> _driverExportRow(DriverStatementEntry entry) {
  return {
    'tripId': entry.tripId,
    'requestedAt': entry.requestedAt?.toIso8601String(),
    'acceptedAt': entry.acceptedAt?.toIso8601String(),
    'arrivedAt': entry.arrivedAt?.toIso8601String(),
    'completedAt': entry.completedAt?.toIso8601String(),
    'clientName': entry.clientName,
    'vehicleName': entry.vehicleName,
    'vehiclePlate': entry.vehiclePlate,
    'status': entry.status.name,
    'pickupAddress': entry.pickupAddress,
    'destinationAddress': entry.destinationAddress,
    'distanceKm': entry.distanceKm,
    'durationSeconds': entry.duration.inSeconds,
    'finalCostMinor': entry.finalCost?.amountMinor,
    'totalDebtMinor': entry.totalDebt?.amountMinor,
    'paymentStatus': entry.paymentStatus.name,
  };
}
