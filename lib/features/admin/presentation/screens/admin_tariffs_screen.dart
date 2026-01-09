import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../tariffs/domain/entities/tariff_config.dart';
import '../../../tariffs/domain/entities/tariff_multipliers.dart';
import '../../../tariffs/domain/use_cases/fetch_tariff_config.dart';
import '../../../tariffs/domain/use_cases/fetch_tariff_multipliers.dart';

class AdminTariffsScreen extends StatelessWidget {
  const AdminTariffsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminTariffsCubit(
        fetchTariffConfigUseCase: serviceLocator<FetchTariffConfigUseCase>(),
        fetchTariffMultipliersUseCase:
            serviceLocator<FetchTariffMultipliersUseCase>(),
      )..load(),
      child: const _AdminTariffsView(),
    );
  }
}

class _AdminTariffsView extends StatelessWidget {
  const _AdminTariffsView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.adminTabTariffs)),
      body: BlocBuilder<AdminTariffsCubit, AdminTariffsState>(
        builder: (context, state) {
          switch (state.status) {
            case AdminTariffsStatus.loading:
              return AppStateView(
                variant: AppStateViewVariant.loading,
                title: l10n.loadingTariffsTitle,
                message: l10n.loadingTariffsMessage,
              );
            case AdminTariffsStatus.error:
              return AppStateView(
                variant: AppStateViewVariant.error,
                title: l10n.errorTariffsTitle,
                message: l10n.errorTariffsMessage,
                action: AppButton(
                  label: l10n.retryAction,
                  onPressed: () => context.read<AdminTariffsCubit>().load(),
                  variant: AppButtonVariant.secondary,
                ),
              );
            case AdminTariffsStatus.empty:
              return AppStateView(
                variant: AppStateViewVariant.empty,
                title: l10n.emptyTariffsTitle,
                message: l10n.emptyTariffsMessage,
              );
            case AdminTariffsStatus.ready:
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  _TariffConfigCard(config: state.config!),
                  const SizedBox(height: AppSpacing.lg),
                  _TariffMultipliersCard(multipliers: state.multipliers!),
                ],
              );
          }
        },
      ),
    );
  }
}

class _TariffConfigCard extends StatelessWidget {
  const _TariffConfigCard({required this.config});

  final TariffConfig config;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.tariffConfigTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.tariffBaseFareLabel(
                (config.baseFareCents / 100).toStringAsFixed(2),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.tariffPerKmLabel(
                (config.perKilometerCents / 100).toStringAsFixed(2),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.tariffPerMinuteLabel(
                (config.perMinuteCents / 100).toStringAsFixed(2),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.tariffWaitingPerMinuteLabel(
                (config.waitingPerMinuteCents / 100).toStringAsFixed(2),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.tariffPenaltyLabel(
                (config.penaltyCents / 100).toStringAsFixed(2),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.tariffMinimumFareLabel(
                (config.minimumFareCents / 100).toStringAsFixed(2),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.tariffNoShowThresholdLabel(
                l10n.durationMinutesValue(
                  config.noShowWaitingThresholdMinutes,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.tariffNoShowFeeLabel(
                (config.noShowFeeCents / 100).toStringAsFixed(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TariffMultipliersCard extends StatelessWidget {
  const _TariffMultipliersCard({required this.multipliers});

  final TariffMultipliers multipliers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.tariffMultipliersTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.tariffHolidayMultiplierLabel(
                multipliers.holidayMultiplier.toStringAsFixed(2),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.tariffTimeBandMultiplierLabel(
                multipliers.timeBandMultiplier.toStringAsFixed(2),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.tariffWeekdayMultiplierLabel(
                multipliers.weekdayMultiplier.toStringAsFixed(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum AdminTariffsStatus { loading, empty, ready, error }

class AdminTariffsState {
  const AdminTariffsState({
    required this.status,
    this.config,
    this.multipliers,
  });

  final AdminTariffsStatus status;
  final TariffConfig? config;
  final TariffMultipliers? multipliers;

  AdminTariffsState copyWith({
    AdminTariffsStatus? status,
    TariffConfig? config,
    TariffMultipliers? multipliers,
  }) {
    return AdminTariffsState(
      status: status ?? this.status,
      config: config ?? this.config,
      multipliers: multipliers ?? this.multipliers,
    );
  }
}

class AdminTariffsCubit extends Cubit<AdminTariffsState> {
  AdminTariffsCubit({
    required FetchTariffConfigUseCase fetchTariffConfigUseCase,
    required FetchTariffMultipliersUseCase fetchTariffMultipliersUseCase,
  })  : _fetchTariffConfigUseCase = fetchTariffConfigUseCase,
        _fetchTariffMultipliersUseCase = fetchTariffMultipliersUseCase,
        super(const AdminTariffsState(status: AdminTariffsStatus.loading));

  final FetchTariffConfigUseCase _fetchTariffConfigUseCase;
  final FetchTariffMultipliersUseCase _fetchTariffMultipliersUseCase;

  Future<void> load() async {
    log('AdminTariffsCubit: loading tariffs.', name: 'AdminTariffsCubit');
    emit(const AdminTariffsState(status: AdminTariffsStatus.loading));
    try {
      final config = await _fetchTariffConfigUseCase.execute();
      final multipliers = await _fetchTariffMultipliersUseCase.execute();
      final isEmpty = config.baseFareCents == 0 &&
          config.perKilometerCents == 0 &&
          config.perMinuteCents == 0 &&
          config.minimumFareCents == 0;
      if (isEmpty) {
        emit(const AdminTariffsState(status: AdminTariffsStatus.empty));
        return;
      }
      emit(
        AdminTariffsState(
          status: AdminTariffsStatus.ready,
          config: config,
          multipliers: multipliers,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'AdminTariffsCubit: failed to load tariffs.',
        name: 'AdminTariffsCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(const AdminTariffsState(status: AdminTariffsStatus.error));
    }
  }
}
