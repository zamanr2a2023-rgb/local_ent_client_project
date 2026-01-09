import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/theme/semantic/app_tones.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_select_field.dart';
import '../../../../app/widgets/app_snackbar.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../domain/entities/report_period.dart';
import '../../domain/entities/trips_report_grouping.dart';
import '../../domain/entities/trips_report_metrics.dart';
import '../../domain/entities/trips_report_request.dart';
import '../../domain/entities/trips_report_result.dart';
import '../../domain/entities/trips_report_row.dart';
import '../../domain/use_cases/build_trips_report.dart';

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminReportsCubit(
        buildTripsReportUseCase: serviceLocator<BuildTripsReportUseCase>(),
      )..load(),
      child: const _AdminReportsView(),
    );
  }
}

class _AdminReportsView extends StatelessWidget {
  const _AdminReportsView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.adminTabReports)),
      body: BlocBuilder<AdminReportsCubit, AdminReportsState>(
        builder: (context, state) {
          switch (state.status) {
            case AdminReportsStatus.loading:
              return AppStateView(
                variant: AppStateViewVariant.loading,
                title: l10n.loadingReportsTitle,
                message: l10n.loadingReportsMessage,
              );
            case AdminReportsStatus.error:
              return AppStateView(
                variant: AppStateViewVariant.error,
                title: l10n.errorReportsTitle,
                message: l10n.errorReportsMessage,
                action: AppButton(
                  label: l10n.retryAction,
                  onPressed: () => context.read<AdminReportsCubit>().load(),
                  variant: AppButtonVariant.secondary,
                ),
              );
            case AdminReportsStatus.empty:
            case AdminReportsStatus.ready:
              return _ReportsContent(state: state);
          }
        },
      ),
    );
  }
}

class _ReportsContent extends StatelessWidget {
  const _ReportsContent({required this.state});

  final AdminReportsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final report = state.report;
    if (report == null) {
      return AppStateView(
        variant: AppStateViewVariant.empty,
        title: l10n.emptyReportsTitle,
        message: l10n.emptyReportsMessage,
      );
    }

    return ListView(
      padding: const EdgeInsets.all(AppSpacingSemantics.gap.section),
      children: [
        _ReportsFiltersCard(state: state),
        const SizedBox(height: AppSpacingSemantics.gap.section),
        _ReportsSummaryCard(summary: report.summary),
        const SizedBox(height: AppSpacingSemantics.gap.section),
        if (report.rows.isEmpty)
          AppStateView(
            variant: AppStateViewVariant.empty,
            title: l10n.emptyReportsTitle,
            message: l10n.emptyReportsMessage,
          )
        else
          _ReportsTableCard(rows: report.rows),
      ],
    );
  }
}

class _ReportsFiltersCard extends StatelessWidget {
  const _ReportsFiltersCard({required this.state});

  final AdminReportsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<AdminReportsCubit>();
    final dateText = l10n.adminReportsDateRangeValue(
      MaterialLocalizations.of(context).formatShortDate(state.period.start),
      MaterialLocalizations.of(context).formatShortDate(state.period.end),
    );
    final report = state.report;

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacingSemantics.gap.section),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.adminReportsFiltersTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacingSemantics.gap.stack),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.adminReportsDateRangeLabel,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacingSemantics.gap.compact),
                      Text(
                        dateText,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacingSemantics.gap.stack),
                AppButton(
                  label: l10n.adminReportsDateRangeCta,
                  onPressed: () => _pickDateRange(context, cubit, state.period),
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.sm,
                ),
              ],
            ),
            const SizedBox(height: AppSpacingSemantics.gap.stack),
            AppSelectField<TripsReportGrouping>(
              value: state.grouping,
              labelText: l10n.adminReportsGroupingLabel,
              items: [
                DropdownMenuItem(
                  value: TripsReportGrouping.client,
                  child: Text(l10n.adminReportsGroupingClient),
                ),
                DropdownMenuItem(
                  value: TripsReportGrouping.driver,
                  child: Text(l10n.adminReportsGroupingDriver),
                ),
                DropdownMenuItem(
                  value: TripsReportGrouping.vehicle,
                  child: Text(l10n.adminReportsGroupingVehicle),
                ),
              ],
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                cubit.load(grouping: value);
              },
              debugLabel: 'adminReportsGrouping',
            ),
            const SizedBox(height: AppSpacingSemantics.gap.stack),
            AppButton(
              label: l10n.adminReportsExportCta,
              onPressed: report == null || report.rows.isEmpty
                  ? null
                  : () => _exportCsv(context, report),
              variant: AppButtonVariant.secondary,
              isFullWidth: true,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDateRange(
    BuildContext context,
    AdminReportsCubit cubit,
    ReportPeriod period,
  ) async {
    final l10n = context.l10n;
    final now = DateTime.now();
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: now,
      initialDateRange: DateTimeRange(start: period.start, end: period.end),
      helpText: l10n.adminReportsDateRangePickerTitle,
    );
    if (selected == null) {
      return;
    }
    await cubit.load(
      period: ReportPeriod(
        start: DateTime(
          selected.start.year,
          selected.start.month,
          selected.start.day,
        ),
        end: DateTime(
          selected.end.year,
          selected.end.month,
          selected.end.day,
          23,
          59,
          59,
          999,
        ),
      ),
    );
  }

  Future<void> _exportCsv(
    BuildContext context,
    TripsReportResult report,
  ) async {
    final l10n = context.l10n;
    final csv = _buildCsv(context, report);
    await Clipboard.setData(ClipboardData(text: csv));
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      AppSnackBar(
        context: context,
        message: l10n.adminReportsExportCopiedMessage,
        tone: Tone.success,
      ),
    );
  }

  String _buildCsv(BuildContext context, TripsReportResult report) {
    final l10n = context.l10n;
    final delimiter = ';';
    final header = [
      _groupingHeaderLabel(l10n, report.grouping),
      l10n.adminReportsMetricTripsLabel,
      l10n.adminReportsMetricDurationLabel,
      l10n.adminReportsMetricDistanceLabel,
      l10n.adminReportsMetricCostLabel,
      l10n.adminReportsMetricDebtLabel,
    ];
    final rows = report.rows.map(
      (row) => [
        _rowTitle(l10n, row),
        row.metrics.tripsCount.toString(),
        _formatDuration(context, row.metrics.totalDurationSeconds),
        _formatDistance(context, row.metrics.totalDistanceMeters),
        _formatCurrency(context, row.metrics.totalCostCents),
        _formatCurrency(context, row.metrics.totalDebtCents),
      ],
    );
    final summaryRow = [
      l10n.adminReportsCsvSummaryLabel,
      report.summary.tripsCount.toString(),
      _formatDuration(context, report.summary.totalDurationSeconds),
      _formatDistance(context, report.summary.totalDistanceMeters),
      _formatCurrency(context, report.summary.totalCostCents),
      _formatCurrency(context, report.summary.totalDebtCents),
    ];
    final lines = [
      _csvLine(header, delimiter),
      ...rows.map((row) => _csvLine(row, delimiter)),
      _csvLine(summaryRow, delimiter),
    ];
    return lines.join('\n');
  }

  String _csvLine(List<String> values, String delimiter) {
    return values.map((value) => _escapeCsv(value, delimiter)).join(delimiter);
  }

  String _escapeCsv(String value, String delimiter) {
    final needsQuotes = value.contains(delimiter) ||
        value.contains('\n') ||
        value.contains('"');
    if (!needsQuotes) {
      return value;
    }
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  String _groupingHeaderLabel(
    AppLocalizations l10n,
    TripsReportGrouping grouping,
  ) {
    switch (grouping) {
      case TripsReportGrouping.client:
        return l10n.adminReportsGroupingClient;
      case TripsReportGrouping.driver:
        return l10n.adminReportsGroupingDriver;
      case TripsReportGrouping.vehicle:
        return l10n.adminReportsGroupingVehicle;
    }
  }

  String _rowTitle(AppLocalizations l10n, TripsReportRow row) {
    final label = row.label;
    switch (row.grouping) {
      case TripsReportGrouping.client:
        return label ?? l10n.adminReportsUnknownClientLabel;
      case TripsReportGrouping.driver:
        if (row.isUnassigned) {
          return l10n.adminReportsUnassignedDriverLabel;
        }
        return label ?? l10n.adminReportsUnknownDriverLabel;
      case TripsReportGrouping.vehicle:
        if (row.isUnassigned) {
          return l10n.adminReportsUnassignedVehicleLabel;
        }
        return label ?? l10n.adminReportsUnknownVehicleLabel;
    }
  }

  String _formatDuration(BuildContext context, int totalSeconds) {
    final l10n = context.l10n;
    final minutes = Duration(seconds: totalSeconds).inMinutes;
    return l10n.durationMinutesValue(minutes);
  }

  String _formatDistance(BuildContext context, int meters) {
    final formatted = formatDecimal(context, meters / 1000, 1);
    return context.l10n.distanceValue(formatted);
  }

  String _formatCurrency(BuildContext context, int cents) {
    return formatCurrency(context, cents / 100);
  }
}

class _ReportsSummaryCard extends StatelessWidget {
  const _ReportsSummaryCard({required this.summary});

  final TripsReportMetrics summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final metrics = [
      _ReportMetric(
        label: l10n.adminReportsMetricTripsLabel,
        value: summary.tripsCount.toString(),
      ),
      _ReportMetric(
        label: l10n.adminReportsMetricDurationLabel,
        value: l10n.durationMinutesValue(
          Duration(seconds: summary.totalDurationSeconds).inMinutes,
        ),
      ),
      _ReportMetric(
        label: l10n.adminReportsMetricDistanceLabel,
        value: l10n.distanceValue(
          formatDecimal(context, summary.totalDistanceMeters / 1000, 1),
        ),
      ),
      _ReportMetric(
        label: l10n.adminReportsMetricCostLabel,
        value: formatCurrency(context, summary.totalCostCents / 100),
      ),
      _ReportMetric(
        label: l10n.adminReportsMetricDebtLabel,
        value: formatCurrency(context, summary.totalDebtCents / 100),
      ),
    ];

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacingSemantics.gap.section),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.adminReportsSummaryTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacingSemantics.gap.stack),
            ..._buildMetricRows(metrics, context),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildMetricRows(
    List<_ReportMetric> metrics,
    BuildContext context,
  ) {
    final rows = <Widget>[];
    for (var index = 0; index < metrics.length; index += 2) {
      final left = metrics[index];
      final right = index + 1 < metrics.length ? metrics[index + 1] : null;
      rows.add(
        Row(
          children: [
            Expanded(child: _ReportMetricTile(metric: left)),
            if (right != null) ...[
              const SizedBox(width: AppSpacingSemantics.gap.section),
              Expanded(child: _ReportMetricTile(metric: right)),
            ],
          ],
        ),
      );
      if (index + 2 < metrics.length) {
        rows.add(const SizedBox(height: AppSpacingSemantics.gap.stack));
      }
    }
    return rows;
  }
}

class _ReportMetric {
  const _ReportMetric({required this.label, required this.value});

  final String label;
  final String value;
}

class _ReportMetricTile extends StatelessWidget {
  const _ReportMetricTile({required this.metric});

  final _ReportMetric metric;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          metric.label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacingSemantics.gap.compact),
        Text(
          metric.value,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}

class _ReportsTableCard extends StatelessWidget {
  const _ReportsTableCard({required this.rows});

  final List<TripsReportRow> rows;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacingSemantics.gap.section),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.adminReportsTableTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacingSemantics.gap.stack),
            for (final row in rows) ...[
              _ReportRowItem(row: row),
              if (row != rows.last) const Divider(height: AppSpacingSemantics.gap.section),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReportRowItem extends StatelessWidget {
  const _ReportRowItem({required this.row});

  final TripsReportRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final metrics = row.metrics;
    final durationText = l10n.durationMinutesValue(
      Duration(seconds: metrics.totalDurationSeconds).inMinutes,
    );
    final distanceText = l10n.distanceValue(
      formatDecimal(context, metrics.totalDistanceMeters / 1000, 1),
    );
    final costText = formatCurrency(context, metrics.totalCostCents / 100);
    final debtText = formatCurrency(context, metrics.totalDebtCents / 100);
    final title = _rowTitle(l10n, row);
    final subtitle = row.secondaryLabel;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacingSemantics.gap.inline),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacingSemantics.gap.compact),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: AppSpacingSemantics.gap.compact),
          Text(
            l10n.adminReportsRowMetrics(
              metrics.tripsCount,
              durationText,
              distanceText,
              costText,
              debtText,
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  String _rowTitle(AppLocalizations l10n, TripsReportRow row) {
    final label = row.label;
    switch (row.grouping) {
      case TripsReportGrouping.client:
        return label ?? l10n.adminReportsUnknownClientLabel;
      case TripsReportGrouping.driver:
        if (row.isUnassigned) {
          return l10n.adminReportsUnassignedDriverLabel;
        }
        return label ?? l10n.adminReportsUnknownDriverLabel;
      case TripsReportGrouping.vehicle:
        if (row.isUnassigned) {
          return l10n.adminReportsUnassignedVehicleLabel;
        }
        return label ?? l10n.adminReportsUnknownVehicleLabel;
    }
  }
}

enum AdminReportsStatus { loading, empty, ready, error }

class AdminReportsState {
  const AdminReportsState({
    required this.status,
    required this.period,
    required this.grouping,
    this.report,
  });

  final AdminReportsStatus status;
  final ReportPeriod period;
  final TripsReportGrouping grouping;
  final TripsReportResult? report;

  factory AdminReportsState.initial() {
    final now = DateTime.now();
    final start = now.subtract(const Duration(days: 7));
    return AdminReportsState(
      status: AdminReportsStatus.loading,
      period: ReportPeriod(start: start, end: now),
      grouping: TripsReportGrouping.client,
    );
  }

  AdminReportsState copyWith({
    AdminReportsStatus? status,
    ReportPeriod? period,
    TripsReportGrouping? grouping,
    TripsReportResult? report,
  }) {
    return AdminReportsState(
      status: status ?? this.status,
      period: period ?? this.period,
      grouping: grouping ?? this.grouping,
      report: report ?? this.report,
    );
  }
}

class AdminReportsCubit extends Cubit<AdminReportsState> {
  AdminReportsCubit({
    required BuildTripsReportUseCase buildTripsReportUseCase,
  })  : _buildTripsReportUseCase = buildTripsReportUseCase,
        super(AdminReportsState.initial());

  final BuildTripsReportUseCase _buildTripsReportUseCase;

  Future<void> load({
    ReportPeriod? period,
    TripsReportGrouping? grouping,
  }) async {
    log('AdminReportsCubit: loading trips report.', name: 'AdminReportsCubit');
    final nextPeriod = period ?? state.period;
    final nextGrouping = grouping ?? state.grouping;
    emit(
      state.copyWith(
        status: AdminReportsStatus.loading,
        period: nextPeriod,
        grouping: nextGrouping,
      ),
    );
    try {
      final report = await _buildTripsReportUseCase.execute(
        TripsReportRequest(period: nextPeriod, grouping: nextGrouping),
      );
      final status = report.rows.isEmpty
          ? AdminReportsStatus.empty
          : AdminReportsStatus.ready;
      emit(
        state.copyWith(
          status: status,
          report: report,
          period: nextPeriod,
          grouping: nextGrouping,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'AdminReportsCubit: failed to load report.',
        name: 'AdminReportsCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(state.copyWith(status: AdminReportsStatus.error));
    }
  }
}
