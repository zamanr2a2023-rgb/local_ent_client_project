import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/theme/semantic/app_tones.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_text_field.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../domain/entities/reservation.dart';
import '../../domain/use_cases/create_reservation.dart';

class CreateReservationScreen extends StatelessWidget {
  const CreateReservationScreen({
    super.key,
    required this.clientId,
  });

  final String clientId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CreateReservationCubit(
        createReservationUseCase: serviceLocator<CreateReservationUseCase>(),
      ),
      child: _CreateReservationView(clientId: clientId),
    );
  }
}

class _CreateReservationView extends StatefulWidget {
  const _CreateReservationView({required this.clientId});

  final String clientId;

  @override
  State<_CreateReservationView> createState() => _CreateReservationViewState();
}

class _CreateReservationViewState extends State<_CreateReservationView> {
  final _pickupLatitudeController = TextEditingController();
  final _pickupLongitudeController = TextEditingController();
  final _destinationLatitudeController = TextEditingController();
  final _destinationLongitudeController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _showFieldErrors = false;

  @override
  void dispose() {
    _pickupLatitudeController.dispose();
    _pickupLongitudeController.dispose();
    _destinationLatitudeController.dispose();
    _destinationLongitudeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.createReservationTitle)),
      body: BlocConsumer<CreateReservationCubit, CreateReservationState>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            current.status == CreateReservationStatus.success &&
            current.reservation != null,
        listener: (context, state) {
          Navigator.of(context).pop(state.reservation);
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacingSemantics.gap.section),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.failureReason != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacingSemantics.gap.stack),
                    child: AppBanner(
                      title: l10n.createReservationErrorTitle,
                      message: _errorMessage(
                        context,
                        state.failureReason ??
                            CreateReservationFailureReason.unknown,
                      ),
                      tone: Tone.error,
                      action: TextButton(
                        onPressed: () =>
                            context.read<CreateReservationCubit>().clearFailure(),
                        child: Text(l10n.dismissAction),
                      ),
                    ),
                  ),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacingSemantics.gap.section),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.reservationDateLabel,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacingSemantics.gap.inline),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _selectedDate == null
                                  ? l10n.reservationDatePlaceholder
                                  : MaterialLocalizations.of(context)
                                      .formatFullDate(_selectedDate!),
                            ),
                          ),
                          AppButton(
                            label: l10n.selectDateCta,
                            variant: AppButtonVariant.secondary,
                            size: AppButtonSize.sm,
                            onPressed: () => _selectDate(context),
                          ),
                        ],
                      ),
                      if (_showFieldErrors && _selectedDate == null)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacingSemantics.gap.compact),
                          child: Text(
                            l10n.reservationDateRequiredError,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                          ),
                        ),
                      const SizedBox(height: AppSpacingSemantics.gap.stack),
                      Text(
                        l10n.reservationTimeLabel,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacingSemantics.gap.inline),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _selectedTime == null
                                  ? l10n.reservationTimePlaceholder
                                  : MaterialLocalizations.of(context)
                                      .formatTimeOfDay(_selectedTime!),
                            ),
                          ),
                          AppButton(
                            label: l10n.selectTimeCta,
                            variant: AppButtonVariant.secondary,
                            size: AppButtonSize.sm,
                            onPressed: () => _selectTime(context),
                          ),
                        ],
                      ),
                      if (_showFieldErrors && _selectedTime == null)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacingSemantics.gap.compact),
                          child: Text(
                            l10n.reservationTimeRequiredError,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacingSemantics.gap.section),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacingSemantics.gap.section),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.reservationPickupSectionTitle,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacingSemantics.gap.inline),
                      AppTextField(
                        controller: _pickupLatitudeController,
                        labelText: l10n.reservationPickupLatitudeLabel,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        errorText: _coordinateErrorText(
                          context,
                          _pickupLatitudeController.text,
                        ),
                        onChanged: (_) => _clearFailureIfNeeded(context),
                      ),
                      const SizedBox(height: AppSpacingSemantics.gap.inline),
                      AppTextField(
                        controller: _pickupLongitudeController,
                        labelText: l10n.reservationPickupLongitudeLabel,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        errorText: _coordinateErrorText(
                          context,
                          _pickupLongitudeController.text,
                        ),
                        onChanged: (_) => _clearFailureIfNeeded(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacingSemantics.gap.section),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacingSemantics.gap.section),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.reservationDestinationSectionTitle,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacingSemantics.gap.inline),
                      AppTextField(
                        controller: _destinationLatitudeController,
                        labelText: l10n.reservationDestinationLatitudeLabel,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        errorText: _coordinateErrorText(
                          context,
                          _destinationLatitudeController.text,
                        ),
                        onChanged: (_) => _clearFailureIfNeeded(context),
                      ),
                      const SizedBox(height: AppSpacingSemantics.gap.inline),
                      AppTextField(
                        controller: _destinationLongitudeController,
                        labelText: l10n.reservationDestinationLongitudeLabel,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        errorText: _coordinateErrorText(
                          context,
                          _destinationLongitudeController.text,
                        ),
                        onChanged: (_) => _clearFailureIfNeeded(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacingSemantics.gap.section),
                AppButton(
                  label: l10n.createReservationSubmitCta,
                  isFullWidth: true,
                  isLoading: state.status == CreateReservationStatus.submitting,
                  onPressed: state.status == CreateReservationStatus.submitting
                      ? null
                      : () => _submit(context),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
    if (selected == null) {
      return;
    }
    if (!context.mounted) {
      return;
    }
    setState(() {
      _selectedDate = selected;
    });
    _clearFailureIfNeeded(context);
  }

  Future<void> _selectTime(BuildContext context) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (selected == null) {
      return;
    }
    if (!context.mounted) {
      return;
    }
    setState(() {
      _selectedTime = selected;
    });
    _clearFailureIfNeeded(context);
  }

  void _submit(BuildContext context) {
    setState(() {
      _showFieldErrors = true;
    });
    if (_selectedDate == null || _selectedTime == null) {
      return;
    }
    final pickupLatitude = _parseCoordinate(_pickupLatitudeController.text);
    final pickupLongitude = _parseCoordinate(_pickupLongitudeController.text);
    final destinationLatitude =
        _parseCoordinate(_destinationLatitudeController.text);
    final destinationLongitude =
        _parseCoordinate(_destinationLongitudeController.text);
    if (pickupLatitude == null ||
        pickupLongitude == null ||
        destinationLatitude == null ||
        destinationLongitude == null) {
      return;
    }
    final scheduledAt = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );
    context.read<CreateReservationCubit>().submit(
          clientId: widget.clientId,
          scheduledAt: scheduledAt,
          pickup: GeoPoint(
            latitude: pickupLatitude,
            longitude: pickupLongitude,
          ),
          destination: GeoPoint(
            latitude: destinationLatitude,
            longitude: destinationLongitude,
          ),
        );
  }

  void _clearFailureIfNeeded(BuildContext context) {
    if (context.read<CreateReservationCubit>().state.failureReason != null) {
      context.read<CreateReservationCubit>().clearFailure();
    }
  }

  String _errorMessage(BuildContext context, CreateReservationFailureReason reason) {
    final l10n = context.l10n;
    switch (reason) {
      case CreateReservationFailureReason.pastTime:
        return l10n.reservationPastTimeError;
      case CreateReservationFailureReason.driverUnavailable:
        return l10n.reservationDriverUnavailableError;
      case CreateReservationFailureReason.vehicleUnavailable:
        return l10n.reservationVehicleUnavailableError;
      case CreateReservationFailureReason.unknown:
        return l10n.genericErrorMessage;
    }
  }

  String? _coordinateErrorText(BuildContext context, String value) {
    if (!_showFieldErrors) {
      return null;
    }
    if (value.trim().isEmpty) {
      return context.l10n.fieldRequiredError;
    }
    if (_parseCoordinate(value) == null) {
      return context.l10n.reservationCoordinateInvalidError;
    }
    return null;
  }

  double? _parseCoordinate(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    return double.tryParse(normalized);
  }
}

enum CreateReservationStatus { idle, submitting, success, failure }

enum CreateReservationFailureReason {
  pastTime,
  driverUnavailable,
  vehicleUnavailable,
  unknown,
}

class CreateReservationState {
  const CreateReservationState({
    required this.status,
    this.failureReason,
    this.reservation,
  });

  final CreateReservationStatus status;
  final CreateReservationFailureReason? failureReason;
  final Reservation? reservation;

  CreateReservationState copyWith({
    CreateReservationStatus? status,
    CreateReservationFailureReason? failureReason,
    Reservation? reservation,
  }) {
    return CreateReservationState(
      status: status ?? this.status,
      failureReason: failureReason,
      reservation: reservation ?? this.reservation,
    );
  }
}

class CreateReservationCubit extends Cubit<CreateReservationState> {
  CreateReservationCubit({
    required CreateReservationUseCase createReservationUseCase,
  })  : _createReservationUseCase = createReservationUseCase,
        super(const CreateReservationState(status: CreateReservationStatus.idle));

  final CreateReservationUseCase _createReservationUseCase;

  Future<void> submit({
    required String clientId,
    required DateTime scheduledAt,
    required GeoPoint pickup,
    required GeoPoint destination,
  }) async {
    log(
      'CreateReservationCubit: submitting for clientId=$clientId.',
      name: 'CreateReservationCubit',
    );
    emit(state.copyWith(
      status: CreateReservationStatus.submitting,
      failureReason: null,
    ));
    try {
      final reservation = await _createReservationUseCase.execute(
        CreateReservationRequest(
          clientId: clientId,
          scheduledAt: scheduledAt,
          pickup: pickup,
          destination: destination,
        ),
      );
      emit(
        CreateReservationState(
          status: CreateReservationStatus.success,
          reservation: reservation,
        ),
      );
    } on ReservationValidationException catch (error) {
      emit(
        CreateReservationState(
          status: CreateReservationStatus.failure,
          failureReason: _mapFailureReason(error.reason),
        ),
      );
    } catch (error, stackTrace) {
      log(
        'CreateReservationCubit: failed to create reservation.',
        name: 'CreateReservationCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        const CreateReservationState(
          status: CreateReservationStatus.failure,
          failureReason: CreateReservationFailureReason.unknown,
        ),
      );
    }
  }

  void clearFailure() {
    emit(
      CreateReservationState(
        status: CreateReservationStatus.idle,
        reservation: state.reservation,
      ),
    );
  }

  CreateReservationFailureReason _mapFailureReason(
    ReservationValidationFailure reason,
  ) {
    switch (reason) {
      case ReservationValidationFailure.pastTime:
        return CreateReservationFailureReason.pastTime;
      case ReservationValidationFailure.driverUnavailable:
        return CreateReservationFailureReason.driverUnavailable;
      case ReservationValidationFailure.vehicleUnavailable:
        return CreateReservationFailureReason.vehicleUnavailable;
    }
  }
}
