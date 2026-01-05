import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../audit/domain/entities/audit_log_entry.dart';
import '../../../audit/domain/use_cases/watch_audit_log.dart';

class AdminAuditScreen extends StatelessWidget {
  const AdminAuditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminAuditCubit(
        watchAuditLogUseCase: serviceLocator<WatchAuditLogUseCase>(),
      )
        ..start(),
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
              return AppStateView(
                variant: AppStateViewVariant.empty,
                title: l10n.emptyAuditTitle,
                message: l10n.emptyAuditMessage,
              );
            case AdminAuditStatus.ready:
              return ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemBuilder: (context, index) =>
                    _AuditEntryCard(entry: state.entries[index]),
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.md),
                itemCount: state.entries.length,
              );
          }
        },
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
    final dateText = MaterialLocalizations.of(context)
        .formatShortDate(entry.timestamp);
    final timeText = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(entry.timestamp));

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.auditEntryTitle(entry.action),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.auditEntryMeta(entry.actorId, entry.targetId ?? '-'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.auditEntryTimestamp(dateText, timeText),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

enum AdminAuditStatus { loading, empty, ready, error }

class AdminAuditState {
  const AdminAuditState({
    required this.status,
    this.entries = const [],
  });

  final AdminAuditStatus status;
  final List<AuditLogEntry> entries;

  AdminAuditState copyWith({
    AdminAuditStatus? status,
    List<AuditLogEntry>? entries,
  }) {
    return AdminAuditState(
      status: status ?? this.status,
      entries: entries ?? this.entries,
    );
  }
}

class AdminAuditCubit extends Cubit<AdminAuditState> {
  AdminAuditCubit({required WatchAuditLogUseCase watchAuditLogUseCase})
      : _watchAuditLogUseCase = watchAuditLogUseCase,
        super(const AdminAuditState(status: AdminAuditStatus.loading));

  final WatchAuditLogUseCase _watchAuditLogUseCase;
  StreamSubscription<List<AuditLogEntry>>? _subscription;

  Future<void> start() async {
    log('AdminAuditCubit: starting audit log.', name: 'AdminAuditCubit');
    emit(const AdminAuditState(status: AdminAuditStatus.loading));
    await _subscription?.cancel();
    _subscription = _watchAuditLogUseCase.execute().listen(
      (entries) {
        if (entries.isEmpty) {
          emit(const AdminAuditState(status: AdminAuditStatus.empty));
          return;
        }
        emit(
          AdminAuditState(
            status: AdminAuditStatus.ready,
            entries: entries,
          ),
        );
      },
      onError: (error, stackTrace) {
        log(
          'AdminAuditCubit: audit log failed.',
          name: 'AdminAuditCubit',
          error: error,
          stackTrace: stackTrace,
        );
        emit(const AdminAuditState(status: AdminAuditStatus.error));
      },
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
