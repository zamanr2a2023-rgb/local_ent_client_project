import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../domain/entities/report_period.dart';
import '../../domain/entities/trips_report_query.dart';
import '../../domain/use_cases/query_trips_report.dart';
import '../../../trips/domain/entities/trip.dart';

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminReportsCubit(
        queryTripsReportUseCase: serviceLocator<QueryTripsReportUseCase>(),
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
              return AppStateView(
                variant: AppStateViewVariant.empty,
                title: l10n.emptyReportsTitle,
                message: l10n.emptyReportsMessage,
              );
            case AdminReportsStatus.ready:
              return ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemBuilder: (context, index) =>
                    _ReportTripCard(trip: state.trips[index]),
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.md),
                itemCount: state.trips.length,
              );
          }
        },
      ),
    );
  }
}

class _ReportTripCard extends StatelessWidget {
  const _ReportTripCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dateText = MaterialLocalizations.of(context)
        .formatShortDate(trip.requestedAt);
    final fareCents = trip.actualFareCents ?? trip.estimatedFareCents ?? 0;

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.reportTripTitle(trip.id),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.reportTripDate(dateText),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.reportTripFare(
                (fareCents / 100).toStringAsFixed(2),
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

enum AdminReportsStatus { loading, empty, ready, error }

class AdminReportsState {
  const AdminReportsState({
    required this.status,
    this.trips = const [],
  });

  final AdminReportsStatus status;
  final List<Trip> trips;

  AdminReportsState copyWith({
    AdminReportsStatus? status,
    List<Trip>? trips,
  }) {
    return AdminReportsState(
      status: status ?? this.status,
      trips: trips ?? this.trips,
    );
  }
}

class AdminReportsCubit extends Cubit<AdminReportsState> {
  AdminReportsCubit({required QueryTripsReportUseCase queryTripsReportUseCase})
      : _queryTripsReportUseCase = queryTripsReportUseCase,
        super(const AdminReportsState(status: AdminReportsStatus.loading));

  final QueryTripsReportUseCase _queryTripsReportUseCase;

  Future<void> load() async {
    log('AdminReportsCubit: loading trips report.', name: 'AdminReportsCubit');
    emit(const AdminReportsState(status: AdminReportsStatus.loading));
    try {
      final now = DateTime.now();
      final start = now.subtract(const Duration(days: 7));
      final trips = await _queryTripsReportUseCase.execute(
        TripsReportQuery(
          period: ReportPeriod(start: start, end: now),
        ),
      );
      if (trips.isEmpty) {
        emit(const AdminReportsState(status: AdminReportsStatus.empty));
        return;
      }
      emit(
        AdminReportsState(status: AdminReportsStatus.ready, trips: trips),
      );
    } catch (error, stackTrace) {
      log(
        'AdminReportsCubit: failed to load report.',
        name: 'AdminReportsCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(const AdminReportsState(status: AdminReportsStatus.error));
    }
  }
}
