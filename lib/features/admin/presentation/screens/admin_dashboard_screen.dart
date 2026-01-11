import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/responsive/app_breakpoints.dart';
import '../../../../app/theme/semantic/app_density_semantics.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../domain/entities/dashboard_metrics.dart';
import '../../domain/use_cases/fetch_dashboard_metrics.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminDashboardCubit(
        fetchDashboardMetricsUseCase:
            serviceLocator<FetchDashboardMetricsUseCase>(),
      )..load(),
      child: const _AdminDashboardView(),
    );
  }
}

class _AdminDashboardView extends StatelessWidget {
  const _AdminDashboardView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.adminTabDashboard)),
      body: BlocBuilder<AdminDashboardCubit, AdminDashboardState>(
        builder: (context, state) {
          switch (state.status) {
            case AdminDashboardStatus.loading:
              return AppStateView(
                variant: AppStateViewVariant.loading,
                title: l10n.loadingDashboardTitle,
                message: l10n.loadingDashboardMessage,
              );
            case AdminDashboardStatus.error:
              return AppStateView(
                variant: AppStateViewVariant.error,
                title: l10n.errorDashboardTitle,
                message: l10n.errorDashboardMessage,
                action: AppButton(
                  label: l10n.retryAction,
                  onPressed: () => context.read<AdminDashboardCubit>().load(),
                  variant: AppButtonVariant.secondary,
                ),
              );
            case AdminDashboardStatus.empty:
              return AppStateView(
                variant: AppStateViewVariant.empty,
                title: l10n.emptyDashboardTitle,
                message: l10n.emptyDashboardMessage,
              );
            case AdminDashboardStatus.ready:
              final metrics = state.metrics!;
              final density = context.recommendedDensity;
              return ListView(
                padding: AppDensitySemantics.contentPadding(density),
                children: [
                  AppCard(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.dashboardRidesTodayLabel(
                              metrics.ridesToday.toString(),
                            ),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          SizedBox(height: AppSpacingSemantics.gapInline),
                          Text(
                            l10n.dashboardActiveDriversLabel(
                              metrics.activeDrivers.toString(),
                            ),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          SizedBox(height: AppSpacingSemantics.gapInline),
                          Text(
                            l10n.dashboardRevenueLabel(
                              (metrics.revenueCents / 100).toStringAsFixed(2),
                            ),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
          }
        },
      ),
    );
  }
}

enum AdminDashboardStatus { loading, empty, ready, error }

class AdminDashboardState {
  const AdminDashboardState({required this.status, this.metrics});

  final AdminDashboardStatus status;
  final DashboardMetrics? metrics;

  AdminDashboardState copyWith({
    AdminDashboardStatus? status,
    DashboardMetrics? metrics,
  }) {
    return AdminDashboardState(
      status: status ?? this.status,
      metrics: metrics ?? this.metrics,
    );
  }
}

class AdminDashboardCubit extends Cubit<AdminDashboardState> {
  AdminDashboardCubit({
    required FetchDashboardMetricsUseCase fetchDashboardMetricsUseCase,
  }) : _fetchDashboardMetricsUseCase = fetchDashboardMetricsUseCase,
       super(const AdminDashboardState(status: AdminDashboardStatus.loading));

  final FetchDashboardMetricsUseCase _fetchDashboardMetricsUseCase;

  Future<void> load() async {
    log('AdminDashboardCubit: loading metrics.', name: 'AdminDashboardCubit');
    emit(const AdminDashboardState(status: AdminDashboardStatus.loading));
    try {
      final metrics = await _fetchDashboardMetricsUseCase.execute();
      final isEmpty =
          metrics.ridesToday == 0 &&
          metrics.activeDrivers == 0 &&
          metrics.revenueCents == 0;
      if (isEmpty) {
        emit(const AdminDashboardState(status: AdminDashboardStatus.empty));
        return;
      }
      emit(
        AdminDashboardState(
          status: AdminDashboardStatus.ready,
          metrics: metrics,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'AdminDashboardCubit: failed to load metrics.',
        name: 'AdminDashboardCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(const AdminDashboardState(status: AdminDashboardStatus.error));
    }
  }
}
