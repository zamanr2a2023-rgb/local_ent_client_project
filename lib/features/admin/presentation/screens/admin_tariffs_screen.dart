import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/theme/responsive/app_breakpoints.dart';
import '../../../../app/theme/semantic/app_density_semantics.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/theme/semantic/app_tones.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_snackbar.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../../app/widgets/app_text_field.dart';
import '../../../tariffs/domain/entities/tariff_config.dart';
import '../../../tariffs/domain/entities/tariff_multipliers.dart';
import '../../../tariffs/domain/use_cases/fetch_tariff_config.dart';
import '../../../tariffs/domain/use_cases/fetch_tariff_multipliers.dart';
import '../../domain/use_cases/update_tariff_config.dart';
import '../../domain/use_cases/update_tariff_multipliers.dart';

class AdminTariffsScreen extends StatelessWidget {
  const AdminTariffsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminTariffsCubit(
        fetchTariffConfigUseCase: serviceLocator<FetchTariffConfigUseCase>(),
        fetchTariffMultipliersUseCase:
            serviceLocator<FetchTariffMultipliersUseCase>(),
        updateTariffConfigUseCase: serviceLocator<UpdateTariffConfigUseCase>(),
        updateTariffMultipliersUseCase:
            serviceLocator<UpdateTariffMultipliersUseCase>(),
      )..load(),
      child: const _AdminTariffsView(),
    );
  }
}

class _AdminTariffsView extends StatefulWidget {
  const _AdminTariffsView();

  @override
  State<_AdminTariffsView> createState() => _AdminTariffsViewState();
}

class _AdminTariffsViewState extends State<_AdminTariffsView> {
  final _baseFareController = TextEditingController();
  final _perKmController = TextEditingController();
  final _perMinuteController = TextEditingController();
  final _waitingPerMinuteController = TextEditingController();
  final _penaltyController = TextEditingController();
  final _minimumFareController = TextEditingController();
  final _cancelBeforeController = TextEditingController();
  final _cancelAfterController = TextEditingController();
  final _noShowThresholdController = TextEditingController();
  final _noShowFeeController = TextEditingController();
  final _holidayMultiplierController = TextEditingController();
  final _timeBandMultiplierController = TextEditingController();
  final _weekdayMultiplierController = TextEditingController();

  @override
  void dispose() {
    _baseFareController.dispose();
    _perKmController.dispose();
    _perMinuteController.dispose();
    _waitingPerMinuteController.dispose();
    _penaltyController.dispose();
    _minimumFareController.dispose();
    _cancelBeforeController.dispose();
    _cancelAfterController.dispose();
    _noShowThresholdController.dispose();
    _noShowFeeController.dispose();
    _holidayMultiplierController.dispose();
    _timeBandMultiplierController.dispose();
    _weekdayMultiplierController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.adminTabTariffs)),
      body: BlocListener<AdminTariffsCubit, AdminTariffsState>(
        listener: (context, state) {
          if (state.config == null || state.multipliers == null) {
            return;
          }
          _syncControllers(context, state.config!, state.multipliers!);
          if (state.saveStatus == AdminTariffsSaveStatus.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              AppSnackBar(
                context: context,
                message: l10n.adminTariffSaveSuccessMessage,
                tone: Tone.success,
              ),
            );
            context.read<AdminTariffsCubit>().clearSaveStatus();
          }
          if (state.saveStatus == AdminTariffsSaveStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              AppSnackBar(
                context: context,
                message: l10n.adminTariffSaveFailedMessage,
                tone: Tone.error,
              ),
            );
            context.read<AdminTariffsCubit>().clearSaveStatus();
          }
        },
        child: BlocBuilder<AdminTariffsCubit, AdminTariffsState>(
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
                  padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
                  children: [
                    _TariffConfigCard(
                      baseFareController: _baseFareController,
                      perKmController: _perKmController,
                      perMinuteController: _perMinuteController,
                      waitingPerMinuteController: _waitingPerMinuteController,
                      penaltyController: _penaltyController,
                      minimumFareController: _minimumFareController,
                      cancelBeforeController: _cancelBeforeController,
                      cancelAfterController: _cancelAfterController,
                      noShowThresholdController: _noShowThresholdController,
                      noShowFeeController: _noShowFeeController,
                      isSaving:
                          state.saveStatus ==
                          AdminTariffsSaveStatus.savingConfig,
                      onSave: () => _saveConfig(context, state.config!),
                    ),
                    SizedBox(height: AppSpacingSemantics.gapSection),
                    _TariffMultipliersCard(
                      holidayController: _holidayMultiplierController,
                      timeBandController: _timeBandMultiplierController,
                      weekdayController: _weekdayMultiplierController,
                      isSaving:
                          state.saveStatus ==
                          AdminTariffsSaveStatus.savingMultipliers,
                      onSave: () => _saveMultipliers(context),
                    ),
                  ],
                );
            }
          },
        ),
      ),
    );
  }

  void _syncControllers(
    BuildContext context,
    TariffConfig config,
    TariffMultipliers multipliers,
  ) {
    if (_baseFareController.text.isNotEmpty) {
      return;
    }
    _baseFareController.text = _formatCurrencyValue(
      context,
      config.baseFareCents,
    );
    _perKmController.text = _formatCurrencyValue(
      context,
      config.perKilometerCents,
    );
    _perMinuteController.text = _formatCurrencyValue(
      context,
      config.perMinuteCents,
    );
    _waitingPerMinuteController.text = _formatCurrencyValue(
      context,
      config.waitingPerMinuteCents,
    );
    _penaltyController.text = _formatCurrencyValue(
      context,
      config.penaltyCents,
    );
    _minimumFareController.text = _formatCurrencyValue(
      context,
      config.minimumFareCents,
    );
    _cancelBeforeController.text = _formatCurrencyValue(
      context,
      config.cancellationFeeBeforeArrivalCents,
    );
    _cancelAfterController.text = _formatCurrencyValue(
      context,
      config.cancellationFeeAfterArrivalCents,
    );
    _noShowThresholdController.text = config.noShowWaitingThresholdMinutes
        .toString();
    _noShowFeeController.text = _formatCurrencyValue(
      context,
      config.noShowFeeCents,
    );
    _holidayMultiplierController.text = multipliers.holidayMultiplier
        .toStringAsFixed(2);
    _timeBandMultiplierController.text = multipliers.timeBandMultiplier
        .toStringAsFixed(2);
    _weekdayMultiplierController.text = multipliers.weekdayMultiplier
        .toStringAsFixed(2);
  }

  String _formatCurrencyValue(BuildContext context, int cents) {
    return formatDecimal(context, cents / 100, 2);
  }

  void _saveConfig(BuildContext context, TariffConfig current) {
    final l10n = context.l10n;
    final baseFareCents = _parseCurrencyCents(
      context,
      _baseFareController.text,
    );
    final perKmCents = _parseCurrencyCents(context, _perKmController.text);
    final perMinuteCents = _parseCurrencyCents(
      context,
      _perMinuteController.text,
    );
    final waitingCents = _parseCurrencyCents(
      context,
      _waitingPerMinuteController.text,
    );
    final penaltyCents = _parseCurrencyCents(context, _penaltyController.text);
    final minimumFareCents = _parseCurrencyCents(
      context,
      _minimumFareController.text,
    );
    final cancelBeforeCents = _parseCurrencyCents(
      context,
      _cancelBeforeController.text,
    );
    final cancelAfterCents = _parseCurrencyCents(
      context,
      _cancelAfterController.text,
    );
    final noShowFeeCents = _parseCurrencyCents(
      context,
      _noShowFeeController.text,
    );
    final noShowThreshold = int.tryParse(
      _noShowThresholdController.text.trim(),
    );
    if ([
      baseFareCents,
      perKmCents,
      perMinuteCents,
      waitingCents,
      penaltyCents,
      minimumFareCents,
      cancelBeforeCents,
      cancelAfterCents,
      noShowFeeCents,
      noShowThreshold,
    ].any((value) => value == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        AppSnackBar(
          context: context,
          message: l10n.adminTariffInvalidMessage,
          tone: Tone.warning,
        ),
      );
      return;
    }
    context.read<AdminTariffsCubit>().saveTariffConfig(
      current.copyWith(
        baseFareCents: baseFareCents!,
        perKilometerCents: perKmCents!,
        perMinuteCents: perMinuteCents!,
        waitingPerMinuteCents: waitingCents!,
        penaltyCents: penaltyCents!,
        minimumFareCents: minimumFareCents!,
        cancellationFeeBeforeArrivalCents: cancelBeforeCents!,
        cancellationFeeAfterArrivalCents: cancelAfterCents!,
        noShowWaitingThresholdMinutes: noShowThreshold!,
        noShowFeeCents: noShowFeeCents!,
      ),
    );
  }

  void _saveMultipliers(BuildContext context) {
    final l10n = context.l10n;
    final holiday = _parseMultiplier(_holidayMultiplierController.text);
    final timeBand = _parseMultiplier(_timeBandMultiplierController.text);
    final weekday = _parseMultiplier(_weekdayMultiplierController.text);
    if ([holiday, timeBand, weekday].any((value) => value == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        AppSnackBar(
          context: context,
          message: l10n.adminTariffInvalidMessage,
          tone: Tone.warning,
        ),
      );
      return;
    }
    context.read<AdminTariffsCubit>().saveTariffMultipliers(
      TariffMultipliers(
        holidayMultiplier: holiday!,
        timeBandMultiplier: timeBand!,
        weekdayMultiplier: weekday!,
      ),
    );
  }

  int? _parseCurrencyCents(BuildContext context, String text) {
    final locale = Localizations.localeOf(context).toString();
    final formatter = NumberFormat.decimalPattern(locale);
    try {
      final value = formatter.parse(text.trim());
      return (value * 100).round();
    } catch (_) {
      return null;
    }
  }

  double? _parseMultiplier(String text) {
    final normalized = text.trim().replaceAll(',', '.');
    return double.tryParse(normalized);
  }
}

class _TariffConfigCard extends StatelessWidget {
  const _TariffConfigCard({
    required this.baseFareController,
    required this.perKmController,
    required this.perMinuteController,
    required this.waitingPerMinuteController,
    required this.penaltyController,
    required this.minimumFareController,
    required this.cancelBeforeController,
    required this.cancelAfterController,
    required this.noShowThresholdController,
    required this.noShowFeeController,
    required this.isSaving,
    required this.onSave,
  });

  final TextEditingController baseFareController;
  final TextEditingController perKmController;
  final TextEditingController perMinuteController;
  final TextEditingController waitingPerMinuteController;
  final TextEditingController penaltyController;
  final TextEditingController minimumFareController;
  final TextEditingController cancelBeforeController;
  final TextEditingController cancelAfterController;
  final TextEditingController noShowThresholdController;
  final TextEditingController noShowFeeController;
  final bool isSaving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final density = context.recommendedDensity;
    final fieldGap = AppDensitySemantics.fieldGap(density);

    return AppCard(
      child: Padding(
        padding: AppDensitySemantics.cardPadding(density),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.tariffConfigTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: AppSpacingSemantics.gapStack),
            AppTextField(
              controller: baseFareController,
              labelText: l10n.adminTariffBaseFareFieldLabel,
              hintText: l10n.adminTariffCurrencyHint,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              enabled: !isSaving,
            ),
            SizedBox(height: fieldGap),
            AppTextField(
              controller: perKmController,
              labelText: l10n.adminTariffPerKmFieldLabel,
              hintText: l10n.adminTariffCurrencyHint,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              enabled: !isSaving,
            ),
            SizedBox(height: fieldGap),
            AppTextField(
              controller: perMinuteController,
              labelText: l10n.adminTariffPerMinuteFieldLabel,
              hintText: l10n.adminTariffCurrencyHint,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              enabled: !isSaving,
            ),
            SizedBox(height: fieldGap),
            AppTextField(
              controller: waitingPerMinuteController,
              labelText: l10n.adminTariffWaitingPerMinuteFieldLabel,
              hintText: l10n.adminTariffCurrencyHint,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              enabled: !isSaving,
            ),
            SizedBox(height: fieldGap),
            AppTextField(
              controller: penaltyController,
              labelText: l10n.adminTariffPenaltyFieldLabel,
              hintText: l10n.adminTariffCurrencyHint,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              enabled: !isSaving,
            ),
            SizedBox(height: fieldGap),
            AppTextField(
              controller: minimumFareController,
              labelText: l10n.adminTariffMinimumFareFieldLabel,
              hintText: l10n.adminTariffCurrencyHint,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              enabled: !isSaving,
            ),
            SizedBox(height: fieldGap),
            AppTextField(
              controller: cancelBeforeController,
              labelText: l10n.adminTariffCancelBeforeFieldLabel,
              hintText: l10n.adminTariffCurrencyHint,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              enabled: !isSaving,
            ),
            SizedBox(height: fieldGap),
            AppTextField(
              controller: cancelAfterController,
              labelText: l10n.adminTariffCancelAfterFieldLabel,
              hintText: l10n.adminTariffCurrencyHint,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              enabled: !isSaving,
            ),
            SizedBox(height: fieldGap),
            AppTextField(
              controller: noShowThresholdController,
              labelText: l10n.adminTariffNoShowThresholdFieldLabel,
              hintText: l10n.adminTariffMinutesHint,
              keyboardType: TextInputType.number,
              enabled: !isSaving,
            ),
            SizedBox(height: fieldGap),
            AppTextField(
              controller: noShowFeeController,
              labelText: l10n.adminTariffNoShowFeeFieldLabel,
              hintText: l10n.adminTariffCurrencyHint,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              enabled: !isSaving,
            ),
            SizedBox(height: AppSpacingSemantics.gapStack),
            AppButton(
              label: l10n.adminTariffSaveConfigCta,
              onPressed: isSaving ? null : onSave,
              isFullWidth: true,
              isLoading: isSaving,
            ),
          ],
        ),
      ),
    );
  }
}

class _TariffMultipliersCard extends StatelessWidget {
  const _TariffMultipliersCard({
    required this.holidayController,
    required this.timeBandController,
    required this.weekdayController,
    required this.isSaving,
    required this.onSave,
  });

  final TextEditingController holidayController;
  final TextEditingController timeBandController;
  final TextEditingController weekdayController;
  final bool isSaving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final density = context.recommendedDensity;
    final fieldGap = AppDensitySemantics.fieldGap(density);

    return AppCard(
      child: Padding(
        padding: AppDensitySemantics.cardPadding(density),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.tariffMultipliersTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: AppSpacingSemantics.gapStack),
            AppTextField(
              controller: holidayController,
              labelText: l10n.adminTariffHolidayMultiplierFieldLabel,
              hintText: l10n.adminTariffMultiplierHint,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              enabled: !isSaving,
            ),
            SizedBox(height: fieldGap),
            AppTextField(
              controller: timeBandController,
              labelText: l10n.adminTariffTimeBandMultiplierFieldLabel,
              hintText: l10n.adminTariffMultiplierHint,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              enabled: !isSaving,
            ),
            SizedBox(height: fieldGap),
            AppTextField(
              controller: weekdayController,
              labelText: l10n.adminTariffWeekdayMultiplierFieldLabel,
              hintText: l10n.adminTariffMultiplierHint,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              enabled: !isSaving,
            ),
            SizedBox(height: AppSpacingSemantics.gapStack),
            AppButton(
              label: l10n.adminTariffSaveMultipliersCta,
              onPressed: isSaving ? null : onSave,
              isFullWidth: true,
              isLoading: isSaving,
            ),
          ],
        ),
      ),
    );
  }
}

enum AdminTariffsStatus { loading, empty, ready, error }

enum AdminTariffsSaveStatus {
  idle,
  savingConfig,
  savingMultipliers,
  success,
  failure,
}

class AdminTariffsState {
  const AdminTariffsState({
    required this.status,
    this.config,
    this.multipliers,
    this.saveStatus = AdminTariffsSaveStatus.idle,
  });

  final AdminTariffsStatus status;
  final TariffConfig? config;
  final TariffMultipliers? multipliers;
  final AdminTariffsSaveStatus saveStatus;

  AdminTariffsState copyWith({
    AdminTariffsStatus? status,
    TariffConfig? config,
    TariffMultipliers? multipliers,
    AdminTariffsSaveStatus? saveStatus,
  }) {
    return AdminTariffsState(
      status: status ?? this.status,
      config: config ?? this.config,
      multipliers: multipliers ?? this.multipliers,
      saveStatus: saveStatus ?? this.saveStatus,
    );
  }
}

class AdminTariffsCubit extends Cubit<AdminTariffsState> {
  AdminTariffsCubit({
    required FetchTariffConfigUseCase fetchTariffConfigUseCase,
    required FetchTariffMultipliersUseCase fetchTariffMultipliersUseCase,
    required UpdateTariffConfigUseCase updateTariffConfigUseCase,
    required UpdateTariffMultipliersUseCase updateTariffMultipliersUseCase,
  }) : _fetchTariffConfigUseCase = fetchTariffConfigUseCase,
       _fetchTariffMultipliersUseCase = fetchTariffMultipliersUseCase,
       _updateTariffConfigUseCase = updateTariffConfigUseCase,
       _updateTariffMultipliersUseCase = updateTariffMultipliersUseCase,
       super(const AdminTariffsState(status: AdminTariffsStatus.loading));

  final FetchTariffConfigUseCase _fetchTariffConfigUseCase;
  final FetchTariffMultipliersUseCase _fetchTariffMultipliersUseCase;
  final UpdateTariffConfigUseCase _updateTariffConfigUseCase;
  final UpdateTariffMultipliersUseCase _updateTariffMultipliersUseCase;

  Future<void> load() async {
    log('AdminTariffsCubit: loading tariffs.', name: 'AdminTariffsCubit');
    emit(
      const AdminTariffsState(
        status: AdminTariffsStatus.loading,
        saveStatus: AdminTariffsSaveStatus.idle,
      ),
    );
    try {
      final config = await _fetchTariffConfigUseCase.execute();
      final multipliers = await _fetchTariffMultipliersUseCase.execute();
      final isEmpty =
          config.baseFareCents == 0 &&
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
          saveStatus: AdminTariffsSaveStatus.idle,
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

  Future<void> saveTariffConfig(TariffConfig config) async {
    emit(state.copyWith(saveStatus: AdminTariffsSaveStatus.savingConfig));
    try {
      await _updateTariffConfigUseCase.execute(config);
      emit(
        state.copyWith(
          config: config,
          saveStatus: AdminTariffsSaveStatus.success,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'AdminTariffsCubit: failed to save tariff config.',
        name: 'AdminTariffsCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(state.copyWith(saveStatus: AdminTariffsSaveStatus.failure));
    }
  }

  Future<void> saveTariffMultipliers(TariffMultipliers multipliers) async {
    emit(state.copyWith(saveStatus: AdminTariffsSaveStatus.savingMultipliers));
    try {
      await _updateTariffMultipliersUseCase.execute(multipliers);
      emit(
        state.copyWith(
          multipliers: multipliers,
          saveStatus: AdminTariffsSaveStatus.success,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'AdminTariffsCubit: failed to save tariff multipliers.',
        name: 'AdminTariffsCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(state.copyWith(saveStatus: AdminTariffsSaveStatus.failure));
    }
  }

  void clearSaveStatus() {
    if (state.saveStatus == AdminTariffsSaveStatus.idle) {
      return;
    }
    emit(state.copyWith(saveStatus: AdminTariffsSaveStatus.idle));
  }
}
