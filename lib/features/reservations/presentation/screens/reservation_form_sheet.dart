import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/theme/semantic/app_tones.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/home/controller/trip_ui_state.dart';
import '../../../home/presentation/widgets/sheets/destination_selection_sheet.dart';
import '../../../home/presentation/widgets/sheets/pickup_selection_sheet.dart';
import '../../../map/presentation/widgets/map_view.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../domain/entities/reservation.dart';
import '../../domain/use_cases/create_reservation.dart';
import '../../domain/use_cases/update_reservation.dart';

class ReservationFormSheet extends StatelessWidget {
  const ReservationFormSheet({
    super.key,
    required this.clientId,
    this.reservation,
  });

  final String clientId;
  final Reservation? reservation;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReservationFormCubit(
        createReservationUseCase: serviceLocator<CreateReservationUseCase>(),
        updateReservationUseCase: serviceLocator<UpdateReservationUseCase>(),
      ),
      child: _ReservationFormView(
        clientId: clientId,
        reservation: reservation,
      ),
    );
  }
}

class _ReservationFormView extends StatefulWidget {
  const _ReservationFormView({
    required this.clientId,
    this.reservation,
  });

  final String clientId;
  final Reservation? reservation;

  @override
  State<_ReservationFormView> createState() => _ReservationFormViewState();
}

class _ReservationFormViewState extends State<_ReservationFormView> {
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  GeoPoint? _pickup;
  GeoPoint? _destination;
  bool _showFieldErrors = false;

  bool get _isEditing => widget.reservation != null;

  @override
  void initState() {
    super.initState();
    final reservation = widget.reservation;
    if (reservation != null) {
      _selectedDate = reservation.scheduledAt;
      _selectedTime = TimeOfDay.fromDateTime(reservation.scheduledAt);
      _pickup = reservation.pickup;
      _destination = reservation.dropoff;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocConsumer<ReservationFormCubit, ReservationFormState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == ReservationFormStatus.success &&
          current.reservation != null,
      listener: (context, state) {
        Navigator.of(context).pop(state.reservation);
      },
      builder: (context, state) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: AppSpacingSemantics.gapSection,
              right: AppSpacingSemantics.gapSection,
              top: AppSpacingSemantics.gapSection,
              bottom: MediaQuery.viewInsetsOf(context).bottom +
                  AppSpacingSemantics.gapSection,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _isEditing
                        ? l10n.editReservationTitle
                        : l10n.createReservationTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  SizedBox(height: AppSpacingSemantics.gapSection),
                  if (state.failureReason != null)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: AppSpacingSemantics.gapStack,
                      ),
                      child: AppBanner(
                        title: _isEditing
                            ? l10n.updateReservationErrorTitle
                            : l10n.createReservationErrorTitle,
                        message: _errorMessage(
                          context,
                          state.failureReason ?? ReservationFormFailureReason.unknown,
                        ),
                        tone: Tone.error,
                        action: TextButton(
                          onPressed: () =>
                              context.read<ReservationFormCubit>().clearFailure(),
                          child: Text(l10n.dismissAction),
                        ),
                      ),
                    ),
                  AppCard(
                    padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.reservationDateLabel,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        SizedBox(height: AppSpacingSemantics.gapInline),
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
                            padding: EdgeInsets.only(
                              top: AppSpacingSemantics.gapCompact,
                            ),
                            child: Text(
                              l10n.reservationDateRequiredError,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                            ),
                          ),
                        SizedBox(height: AppSpacingSemantics.gapStack),
                        Text(
                          l10n.reservationTimeLabel,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        SizedBox(height: AppSpacingSemantics.gapInline),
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
                            padding: EdgeInsets.only(
                              top: AppSpacingSemantics.gapCompact,
                            ),
                            child: Text(
                              l10n.reservationTimeRequiredError,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacingSemantics.gapSection),
                  _LocationCard(
                    title: l10n.reservationPickupSectionTitle,
                    value: _locationLabel(context, _pickup),
                    actionLabel: l10n.reservationSelectPickupCta,
                    errorText: _locationErrorText(context, _pickup),
                    onPressed: () => _selectLocation(
                      context,
                      ReservationLocationType.pickup,
                    ),
                  ),
                  SizedBox(height: AppSpacingSemantics.gapSection),
                  _LocationCard(
                    title: l10n.reservationDestinationSectionTitle,
                    value: _locationLabel(context, _destination),
                    actionLabel: l10n.reservationSelectDestinationCta,
                    errorText: _locationErrorText(context, _destination),
                    onPressed: () => _selectLocation(
                      context,
                      ReservationLocationType.destination,
                    ),
                  ),
                  SizedBox(height: AppSpacingSemantics.gapSection),
                  AppButton(
                    label: _isEditing
                        ? l10n.updateReservationSubmitCta
                        : l10n.createReservationSubmitCta,
                    isFullWidth: true,
                    isLoading: state.status == ReservationFormStatus.submitting,
                    onPressed: state.status == ReservationFormStatus.submitting
                        ? null
                        : () => _submit(context),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
    if (selected == null || !context.mounted) {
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
    if (selected == null || !context.mounted) {
      return;
    }
    setState(() {
      _selectedTime = selected;
    });
    _clearFailureIfNeeded(context);
  }

  Future<void> _selectLocation(
    BuildContext context,
    ReservationLocationType type,
  ) async {
    log('ReservationFormSheet: selecting location type=${type.name}.',
        name: 'ReservationFormSheet');
    final selected = await showModalBottomSheet<GeoPoint>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ReservationLocationSelectionSheet(
        type: type,
        initialPoint: _initialLocation(type),
      ),
    );
    if (!context.mounted || selected == null) {
      return;
    }
    setState(() {
      if (type == ReservationLocationType.pickup) {
        _pickup = selected;
      } else {
        _destination = selected;
      }
    });
    _clearFailureIfNeeded(context);
  }

  GeoPoint _initialLocation(ReservationLocationType type) {
    if (type == ReservationLocationType.pickup && _pickup != null) {
      return _pickup!;
    }
    if (type == ReservationLocationType.destination && _destination != null) {
      return _destination!;
    }
    return const GeoPoint(latitude: 38.7223, longitude: -9.1393);
  }

  void _submit(BuildContext context) {
    setState(() {
      _showFieldErrors = true;
    });
    if (_selectedDate == null ||
        _selectedTime == null ||
        _pickup == null ||
        _destination == null) {
      return;
    }
    final scheduledAt = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );
    context.read<ReservationFormCubit>().submit(
          clientId: widget.clientId,
          scheduledAt: scheduledAt,
          pickup: _pickup!,
          destination: _destination!,
          reservation: widget.reservation,
        );
  }

  void _clearFailureIfNeeded(BuildContext context) {
    if (context.read<ReservationFormCubit>().state.failureReason != null) {
      context.read<ReservationFormCubit>().clearFailure();
    }
  }

  String _locationLabel(BuildContext context, GeoPoint? point) {
    if (point == null) {
      return context.l10n.reservationLocationPlaceholder;
    }
    final latitude = formatDecimal(context, point.latitude, 4);
    final longitude = formatDecimal(context, point.longitude, 4);
    return '$latitude, $longitude';
  }

  String? _locationErrorText(BuildContext context, GeoPoint? point) {
    if (!_showFieldErrors) {
      return null;
    }
    if (point == null) {
      return context.l10n.fieldRequiredError;
    }
    return null;
  }

  String _errorMessage(BuildContext context, ReservationFormFailureReason reason) {
    final l10n = context.l10n;
    switch (reason) {
      case ReservationFormFailureReason.pastTime:
        return l10n.reservationPastTimeError;
      case ReservationFormFailureReason.driverUnavailable:
        return l10n.reservationDriverUnavailableError;
      case ReservationFormFailureReason.vehicleUnavailable:
        return l10n.reservationVehicleUnavailableError;
      case ReservationFormFailureReason.unknown:
        return l10n.genericErrorMessage;
    }
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.title,
    required this.value,
    required this.actionLabel,
    required this.onPressed,
    this.errorText,
  });

  final String title;
  final String value;
  final String actionLabel;
  final VoidCallback onPressed;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          SizedBox(height: AppSpacingSemantics.gapInline),
          Text(value, style: Theme.of(context).textTheme.bodyMedium),
          if (errorText != null) ...[
            SizedBox(height: AppSpacingSemantics.gapCompact),
            Text(
              errorText!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
          ],
          SizedBox(height: AppSpacingSemantics.gapStack),
          AppButton(
            label: actionLabel,
            onPressed: onPressed,
            variant: AppButtonVariant.secondary,
            size: AppButtonSize.sm,
          ),
        ],
      ),
    );
  }
}

enum ReservationLocationType { pickup, destination }

class _ReservationLocationSelectionSheet extends StatefulWidget {
  const _ReservationLocationSelectionSheet({
    required this.type,
    required this.initialPoint,
  });

  final ReservationLocationType type;
  final GeoPoint initialPoint;

  @override
  State<_ReservationLocationSelectionSheet> createState() =>
      _ReservationLocationSelectionSheetState();
}

class _ReservationLocationSelectionSheetState
    extends State<_ReservationLocationSelectionSheet> {
  late GeoPoint _selectedPoint;

  @override
  void initState() {
    super.initState();
    _selectedPoint = widget.initialPoint;
  }

  @override
  Widget build(BuildContext context) {
    final cameraPosition = CameraPosition(
      target: LatLng(_selectedPoint.latitude, _selectedPoint.longitude),
      zoom: 13,
    );
    final markers = {
      Marker(
        markerId: const MarkerId('selection'),
        position: LatLng(_selectedPoint.latitude, _selectedPoint.longitude),
      ),
    };

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 220,
              child: MapView(
                markers: markers,
                cameraPosition: cameraPosition,
                onCameraMove: _handleCameraMove,
              ),
            ),
            if (widget.type == ReservationLocationType.pickup)
              PickupSelectionSheet(
                tripUiState: const PickupSelectionState(),
                pickupValue: _formatCoordinateLabel(context, _selectedPoint),
                onConfirmPickup: _confirmSelection,
                onCancel: () => Navigator.of(context).pop(),
              )
            else
              DestinationSelectionSheet(
                tripUiState: const DestinationSelectionState(),
                destinationValue: _formatCoordinateLabel(context, _selectedPoint),
                onConfirmDestination: _confirmSelection,
                onBack: () => Navigator.of(context).pop(),
              ),
          ],
        ),
      ),
    );
  }

  void _handleCameraMove(CameraPosition position) {
    setState(() {
      _selectedPoint = GeoPoint(
        latitude: position.target.latitude,
        longitude: position.target.longitude,
      );
    });
  }

  void _confirmSelection() {
    Navigator.of(context).pop(_selectedPoint);
  }

  String _formatCoordinateLabel(BuildContext context, GeoPoint point) {
    final latitude = formatDecimal(context, point.latitude, 4);
    final longitude = formatDecimal(context, point.longitude, 4);
    return '$latitude, $longitude';
  }
}

enum ReservationFormStatus { idle, submitting, success, failure }

enum ReservationFormFailureReason {
  pastTime,
  driverUnavailable,
  vehicleUnavailable,
  unknown,
}

class ReservationFormState {
  const ReservationFormState({
    required this.status,
    this.failureReason,
    this.reservation,
  });

  final ReservationFormStatus status;
  final ReservationFormFailureReason? failureReason;
  final Reservation? reservation;

  ReservationFormState copyWith({
    ReservationFormStatus? status,
    ReservationFormFailureReason? failureReason,
    Reservation? reservation,
  }) {
    return ReservationFormState(
      status: status ?? this.status,
      failureReason: failureReason ?? this.failureReason,
      reservation: reservation ?? this.reservation,
    );
  }
}

class ReservationFormCubit extends Cubit<ReservationFormState> {
  ReservationFormCubit({
    required CreateReservationUseCase createReservationUseCase,
    required UpdateReservationUseCase updateReservationUseCase,
  })  : _createReservationUseCase = createReservationUseCase,
        _updateReservationUseCase = updateReservationUseCase,
        super(const ReservationFormState(status: ReservationFormStatus.idle));

  final CreateReservationUseCase _createReservationUseCase;
  final UpdateReservationUseCase _updateReservationUseCase;

  Future<void> submit({
    required String clientId,
    required DateTime scheduledAt,
    required GeoPoint pickup,
    required GeoPoint destination,
    Reservation? reservation,
  }) async {
    final isEditing = reservation != null;
    final editingReservation = reservation;
    log(
      'ReservationFormCubit: submitting ${isEditing ? 'edit' : 'create'} for '
      'clientId=$clientId.',
      name: 'ReservationFormCubit',
    );
    emit(state.copyWith(
      status: ReservationFormStatus.submitting,
      failureReason: null,
    ));
    try {
      final result = editingReservation != null
          ? await _updateReservationUseCase.execute(
              UpdateReservationRequest(
                reservation: editingReservation,
                scheduledAt: scheduledAt,
                pickup: pickup,
                destination: destination,
              ),
            )
          : await _createReservationUseCase.execute(
              CreateReservationRequest(
                clientId: clientId,
                scheduledAt: scheduledAt,
                pickup: pickup,
                destination: destination,
              ),
            );
      emit(
        ReservationFormState(
          status: ReservationFormStatus.success,
          reservation: result,
        ),
      );
    } on ReservationValidationException catch (error) {
      emit(
        ReservationFormState(
          status: ReservationFormStatus.failure,
          failureReason: _mapFailureReason(error.reason),
        ),
      );
    } catch (error, stackTrace) {
      log(
        'ReservationFormCubit: failed to submit reservation.',
        name: 'ReservationFormCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        const ReservationFormState(
          status: ReservationFormStatus.failure,
          failureReason: ReservationFormFailureReason.unknown,
        ),
      );
    }
  }

  void clearFailure() {
    emit(
      ReservationFormState(
        status: ReservationFormStatus.idle,
        reservation: state.reservation,
      ),
    );
  }

  ReservationFormFailureReason _mapFailureReason(
    ReservationValidationFailure reason,
  ) {
    switch (reason) {
      case ReservationValidationFailure.pastTime:
        return ReservationFormFailureReason.pastTime;
      case ReservationValidationFailure.driverUnavailable:
        return ReservationFormFailureReason.driverUnavailable;
      case ReservationValidationFailure.vehicleUnavailable:
        return ReservationFormFailureReason.vehicleUnavailable;
    }
  }
}
