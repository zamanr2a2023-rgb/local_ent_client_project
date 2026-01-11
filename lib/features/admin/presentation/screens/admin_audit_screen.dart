import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/theme/responsive/app_breakpoints.dart';
import '../../../../app/theme/semantic/app_density_semantics.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_select_field.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../audit/domain/entities/audit_log_action_filter.dart';
import '../../../audit/domain/entities/audit_log_entry.dart';
import '../../../audit/domain/entities/audit_log_filter.dart';
import '../../../audit/domain/entities/audit_log_period.dart';
import '../../../audit/domain/use_cases/filter_audit_log.dart';

class AdminAuditScreen extends StatelessWidget {
  const AdminAuditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminAuditCubit(
        filterAuditLogUseCase: serviceLocator<FilterAuditLogUseCase>(),
      )..start(),
      child: const _AdminAuditView(),
    );
  }
}

class _AdminAuditView extends StatelessWidget {
  const _AdminAuditView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.adminTabAudit)),
      body: BlocBuilder<AdminAuditCubit, AdminAuditState>(
        builder: (context, state) {
          switch (state.status) {
            case AdminAuditStatus.loading:
              return AppStateView(
                variant: AppStateViewVariant.loading,
                title: l10n.loadingAuditTitle,
                message: l10n.loadingAuditMessage,
              );
            case AdminAuditStatus.error:
              return AppStateView(
                variant: AppStateViewVariant.error,
                title: l10n.errorAuditTitle,
                message: l10n.errorAuditMessage,
                action: AppButton(
                  label: l10n.retryAction,
                  onPressed: () => context.read<AdminAuditCubit>().start(),
                  variant: AppButtonVariant.secondary,
                ),
              );
            case AdminAuditStatus.empty:
            case AdminAuditStatus.ready:
              return _AuditContent(state: state);
          }
        },
      ),
    );
  }
}

class _AuditContent extends StatelessWidget {
  const _AuditContent({required this.state});

  final AdminAuditState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final density = context.recommendedDensity;
    return ListView(
      padding: AppDensitySemantics.contentPadding(density),
      children: [
        _AuditFiltersCard(state: state),
        SizedBox(height: AppSpacingSemantics.gapSection),
        if (state.entries.isEmpty)
          AppStateView(
            variant: AppStateViewVariant.empty,
            title: l10n.emptyAuditTitle,
            message: l10n.emptyAuditMessage,
          )
        else
          ..._buildEntries(state.entries),
      ],
    );
  }

  List<Widget> _buildEntries(List<AuditLogEntry> entries) {
    final tiles = <Widget>[];
    for (final entry in entries) {
      tiles.add(_AuditEntryCard(entry: entry));
      if (entry != entries.last) {
        tiles.add(SizedBox(height: AppSpacingSemantics.gapStack));
      }
    }
    return tiles;
  }
}

class _AuditFiltersCard extends StatelessWidget {
  const _AuditFiltersCard({required this.state});

  final AdminAuditState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<AdminAuditCubit>();
    final dateText = l10n.adminAuditDateRangeValue(
      MaterialLocalizations.of(
        context,
      ).formatShortDate(state.filter.period.start),
      MaterialLocalizations.of(
        context,
      ).formatShortDate(state.filter.period.end),
    );

    return AppCard(
      child: Padding(
        padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.adminAuditFiltersTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: AppSpacingSemantics.gapStack),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.adminAuditDateRangeLabel,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      SizedBox(height: AppSpacingSemantics.gapCompact),
                      Text(
                        dateText,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacingSemantics.gapStack),
                AppButton(
                  label: l10n.adminAuditDateRangeCta,
                  onPressed: () => _pickDateRange(context, cubit, state.filter),
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.sm,
                ),
              ],
            ),
            SizedBox(height: AppSpacingSemantics.gapStack),
            AppSelectField<AuditLogActionFilter>(
              value: state.filter.actionFilter,
              labelText: l10n.adminAuditActionLabel,
              items: [
                DropdownMenuItem(
                  value: AuditLogActionFilter.all,
                  child: Text(l10n.adminAuditActionAll),
                ),
                DropdownMenuItem(
                  value: AuditLogActionFilter.balanceAdjustments,
                  child: Text(l10n.adminAuditActionBalance),
                ),
                DropdownMenuItem(
                  value: AuditLogActionFilter.tariffChanges,
                  child: Text(l10n.adminAuditActionTariff),
                ),
              ],
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                cubit.updateFilter(state.filter.copyWith(actionFilter: value));
              },
              debugLabel: 'adminAuditAction',
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDateRange(
    BuildContext context,
    AdminAuditCubit cubit,
    AuditLogFilter filter,
  ) async {
    final l10n = context.l10n;
    final now = DateTime.now();
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: now,
      initialDateRange: DateTimeRange(
        start: filter.period.start,
        end: filter.period.end,
      ),
      helpText: l10n.adminAuditDateRangePickerTitle,
    );
    if (selected == null) {
      return;
    }
    await cubit.updateFilter(
      filter.copyWith(
        period: AuditLogPeriod(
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
      ),
    );
  }
}

class _AuditEntryCard extends StatelessWidget {
  const _AuditEntryCard({required this.entry});

  final AuditLogEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dateText = MaterialLocalizations.of(
      context,
    ).formatShortDate(entry.timestamp);
    final timeText = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(entry.timestamp));
    final title = _actionTitle(l10n, entry);
    final detail = _actionDetail(context, l10n, entry);

    return AppCard(
      child: Padding(
        padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            SizedBox(height: AppSpacingSemantics.gapCompact),
            Text(
              l10n.auditEntryMeta(entry.actorId, entry.targetId ?? '-'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (detail != null) ...[
              SizedBox(height: AppSpacingSemantics.gapCompact),
              Text(detail, style: Theme.of(context).textTheme.bodySmall),
            ],
            SizedBox(height: AppSpacingSemantics.gapCompact),
            Text(
              l10n.auditEntryTimestamp(dateText, timeText),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  String _actionTitle(AppLocalizations l10n, AuditLogEntry entry) {
    switch (entry.action) {
      case _balanceAdjustmentAction:
        return l10n.adminAuditBalanceAdjustmentTitle;
      case _tariffUpdateAction:
        return l10n.adminAuditTariffUpdateTitle;
      case _tariffMultiplierUpdateAction:
        return l10n.adminAuditTariffMultiplierUpdateTitle;
      default:
        return l10n.auditEntryTitle(entry.action);
    }
  }

  String? _actionDetail(
    BuildContext context,
    AppLocalizations l10n,
    AuditLogEntry entry,
  ) {
    final metadata = entry.metadata;
    if (metadata == null) {
      return null;
    }
    switch (entry.action) {
      case _balanceAdjustmentAction:
        final deltaText = _signedCurrency(
          context,
          int.tryParse(metadata['deltaCents'] ?? ''),
        );
        if (deltaText == null) {
          return null;
        }
        final reason = metadata['reason'];
        if (reason == null || reason.isEmpty) {
          return l10n.adminAuditBalanceAdjustmentDetail(deltaText, '-');
        }
        return l10n.adminAuditBalanceAdjustmentDetail(deltaText, reason);
      case _tariffUpdateAction:
        final base = _formatCurrencyFromMetadata(
          context,
          metadata['baseFareCents'],
        );
        final perKm = _formatCurrencyFromMetadata(
          context,
          metadata['perKilometerCents'],
        );
        final perMinute = _formatCurrencyFromMetadata(
          context,
          metadata['perMinuteCents'],
        );
        if (base == null || perKm == null || perMinute == null) {
          return null;
        }
        return l10n.adminAuditTariffUpdateDetail(base, perKm, perMinute);
      case _tariffMultiplierUpdateAction:
        final holiday = _formatMultiplier(
          metadata['holidayMultiplier'],
          context,
        );
        final timeBand = _formatMultiplier(
          metadata['timeBandMultiplier'],
          context,
        );
        final weekday = _formatMultiplier(
          metadata['weekdayMultiplier'],
          context,
        );
        if (holiday == null || timeBand == null || weekday == null) {
          return null;
        }
        return l10n.adminAuditTariffMultiplierUpdateDetail(
          holiday,
          timeBand,
          weekday,
        );
      default:
        return null;
    }
  }

  String? _formatCurrencyFromMetadata(BuildContext context, String? value) {
    final cents = int.tryParse(value ?? '');
    if (cents == null) {
      return null;
    }
    return formatCurrency(context, cents / 100);
  }

  String? _signedCurrency(BuildContext context, int? cents) {
    if (cents == null) {
      return null;
    }
    final formatted = formatCurrency(context, cents.abs() / 100);
    return cents >= 0 ? '+$formatted' : '-$formatted';
  }

  String? _formatMultiplier(String? value, BuildContext context) {
    final parsed = double.tryParse(value ?? '');
    if (parsed == null) {
      return null;
    }
    return formatDecimal(context, parsed, 2);
  }
}

enum AdminAuditStatus { loading, empty, ready, error }

class AdminAuditState {
  const AdminAuditState({
    required this.status,
    required this.filter,
    this.entries = const [],
  });

  final AdminAuditStatus status;
  final AuditLogFilter filter;
  final List<AuditLogEntry> entries;

  AdminAuditState copyWith({
    AdminAuditStatus? status,
    AuditLogFilter? filter,
    List<AuditLogEntry>? entries,
  }) {
    return AdminAuditState(
      status: status ?? this.status,
      filter: filter ?? this.filter,
      entries: entries ?? this.entries,
    );
  }
}

class AdminAuditCubit extends Cubit<AdminAuditState> {
  AdminAuditCubit({required FilterAuditLogUseCase filterAuditLogUseCase})
    : _filterAuditLogUseCase = filterAuditLogUseCase,
      super(
        AdminAuditState(
          status: AdminAuditStatus.loading,
          filter: _defaultFilter(),
        ),
      );

  final FilterAuditLogUseCase _filterAuditLogUseCase;
  StreamSubscription<List<AuditLogEntry>>? _subscription;

  Future<void> start() async {
    log('AdminAuditCubit: starting audit log.', name: 'AdminAuditCubit');
    emit(state.copyWith(status: AdminAuditStatus.loading));
    await _subscription?.cancel();
    _subscription = _filterAuditLogUseCase
        .execute(state.filter)
        .listen(
          (entries) {
            if (entries.isEmpty) {
              emit(state.copyWith(status: AdminAuditStatus.empty, entries: []));
              return;
            }
            emit(
              state.copyWith(status: AdminAuditStatus.ready, entries: entries),
            );
          },
          onError: (error, stackTrace) {
            log(
              'AdminAuditCubit: audit log failed.',
              name: 'AdminAuditCubit',
              error: error,
              stackTrace: stackTrace,
            );
            emit(state.copyWith(status: AdminAuditStatus.error));
          },
        );
  }

  Future<void> updateFilter(AuditLogFilter filter) async {
    log('AdminAuditCubit: updating audit filter.', name: 'AdminAuditCubit');
    emit(state.copyWith(filter: filter));
    await start();
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}

AuditLogFilter _defaultFilter() {
  final now = DateTime.now();
  final start = now.subtract(const Duration(days: 30));
  return AuditLogFilter(
    actionFilter: AuditLogActionFilter.all,
    period: AuditLogPeriod(start: start, end: now),
  );
}

const String _balanceAdjustmentAction = 'balance_adjustment';
const String _tariffUpdateAction = 'tariff_update';
const String _tariffMultiplierUpdateAction = 'tariff_multiplier_update';
