import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../trips/domain/entities/reservation.dart';
import '../../../trips/domain/entities/reservation_draft.dart';
import '../../../trips/domain/entities/reservation_recurrence_metadata.dart';
import '../../../trips/domain/entities/reservation_status.dart';
import '../../../trips/application/providers/reservation_domain_providers.dart';
import '../../../trips/domain/usecases/cancel_reservation.dart';
import '../../../trips/domain/usecases/cancel_recurring_reservation_series.dart';
import '../../../trips/domain/usecases/create_reservation.dart';
import '../../../trips/domain/usecases/create_recurring_reservation_series.dart';
import '../../../trips/domain/usecases/update_recurring_reservation_series.dart';
import '../../../trips/domain/usecases/update_reservation.dart';

enum ReservationActionFailure { missingData, failed }

class ReservationActionState {
  const ReservationActionState({
    required this.isSubmitting,
    required this.failure,
  });

  final bool isSubmitting;
  final ReservationActionFailure? failure;

  ReservationActionState copyWith({
    bool? isSubmitting,
    ReservationActionFailure? failure,
  }) {
    return ReservationActionState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      failure: failure,
    );
  }
}

class ReservationActionController
    extends StateNotifier<ReservationActionState> {
  ReservationActionController(
    this._createReservation,
    this._createRecurringReservationSeries,
    this._updateReservation,
    this._updateRecurringReservationSeries,
    this._cancelReservation,
    this._cancelRecurringReservationSeries,
    this._getCurrentUserId,
  ) : super(
        const ReservationActionState(
          isSubmitting: false,
          failure: null,
        ),
      );

  final CreateReservation _createReservation;
  final CreateRecurringReservationSeries _createRecurringReservationSeries;
  final UpdateReservation _updateReservation;
  final UpdateRecurringReservationSeries _updateRecurringReservationSeries;
  final CancelReservation _cancelReservation;
  final CancelRecurringReservationSeries _cancelRecurringReservationSeries;
  final GetCurrentUserId _getCurrentUserId;

  Future<Reservation?> create(ReservationDraft? draft) async {
    final clientId = _getCurrentUserId();
    if (clientId == null || clientId.isEmpty) {
      developer.log(
        'Cliente autenticado indisponível para criar reserva.',
        name: 'ReservationActionController',
      );
      state = state.copyWith(failure: ReservationActionFailure.missingData);
      return null;
    }
    if (draft == null ||
        draft.pickup == null ||
        draft.destination == null ||
        draft.transportType == null) {
      developer.log(
        'Rascunho incompleto para criar reserva.',
        name: 'ReservationActionController',
      );
      state = state.copyWith(failure: ReservationActionFailure.missingData);
      return null;
    }
    state = state.copyWith(isSubmitting: true, failure: null);
    try {
      final reservation = draft.isRecurring
          ? await _createRecurringPlaceholder(clientId: clientId, draft: draft)
          : await _createReservation(
              clientId: clientId,
              draft: draft,
            );
      state = state.copyWith(isSubmitting: false);
      return reservation;
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao criar reserva: $error',
        name: 'ReservationActionController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isSubmitting: false,
        failure: ReservationActionFailure.failed,
      );
      return null;
    }
  }

  Future<void> update(
    Reservation reservation, {
    required ReservationDraft? draft,
  }) async {
    state = state.copyWith(isSubmitting: true, failure: null);
    try {
      if (reservation.recurrence != null && draft?.recurringSeries != null) {
        await _updateRecurringReservationSeries(
          clientId: reservation.clientId,
          reservation: reservation,
          draft: draft!,
        );
      } else {
        await _updateReservation(reservation);
      }
      state = state.copyWith(isSubmitting: false);
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao atualizar reserva: $error',
        name: 'ReservationActionController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isSubmitting: false,
        failure: ReservationActionFailure.failed,
      );
    }
  }

  Future<Reservation?> cancel(Reservation reservation) async {
    state = state.copyWith(isSubmitting: true, failure: null);
    try {
      final updated = reservation.recurrence != null
          ? await _cancelRecurringSeriesPlaceholder(reservation)
          : await _cancelReservation(reservation);
      state = state.copyWith(isSubmitting: false);
      return updated;
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao cancelar reserva: $error',
        name: 'ReservationActionController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isSubmitting: false,
        failure: ReservationActionFailure.failed,
      );
      return null;
    }
  }

  Future<Reservation> _createRecurringPlaceholder({
    required String clientId,
    required ReservationDraft draft,
  }) async {
    final result = await _createRecurringReservationSeries(
      clientId: clientId,
      draft: draft,
    );
    final recurring = draft.recurringSeries;
    final scheduledLocal = draft.scheduledAt.toLocal();
    return Reservation(
      id: result.seriesId,
      clientId: clientId,
      scheduledAt: draft.scheduledAt,
      status: ReservationStatus.scheduled,
      pickup: draft.pickup!,
      destination: draft.destination!,
      transportType: draft.transportType!,
      recurrence: recurring == null
          ? null
          : ReservationRecurrenceMetadata(
              seriesId: result.seriesId,
              seriesName: recurring.name,
              timeZone: recurring.timeZone,
              occurrenceKey: _formatLocalDate(scheduledLocal),
              localDateKey: _formatLocalDate(scheduledLocal),
              localTime: _formatLocalTime(scheduledLocal),
              reminderOffsetsMinutes: recurring.reminderOffsetsMinutes,
              notifyAtStart: recurring.notifyAtStart,
              daysOfWeek: recurring.daysOfWeek,
              startDateLocal: _formatLocalDate(scheduledLocal),
              endDateLocal: _formatLocalDate(recurring.endDate),
            ),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  Future<Reservation> _cancelRecurringSeriesPlaceholder(
    Reservation reservation,
  ) async {
    final seriesId = reservation.recurrence?.seriesId;
    if (seriesId == null || seriesId.isEmpty) {
      throw ArgumentError('Série recorrente inválida.');
    }
    await _cancelRecurringReservationSeries(
      clientId: reservation.clientId,
      seriesId: seriesId,
    );
    return Reservation(
      id: reservation.id,
      clientId: reservation.clientId,
      scheduledAt: reservation.scheduledAt,
      status: ReservationStatus.cancelled,
      pickup: reservation.pickup,
      destination: reservation.destination,
      transportType: reservation.transportType,
      assignedDriverId: reservation.assignedDriverId,
      recurrence: reservation.recurrence,
      createdAt: reservation.createdAt,
      updatedAt: DateTime.now(),
    );
  }

  String _formatLocalDate(DateTime value) {
    final year = value.year.toString().padLeft(4, '0');
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String _formatLocalTime(DateTime value) {
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

final reservationActionProvider =
    StateNotifierProvider.autoDispose<
      ReservationActionController,
      ReservationActionState
    >((ref) {
      return ReservationActionController(
        ref.watch(createReservationProvider),
        ref.watch(createRecurringReservationSeriesProvider),
        ref.watch(updateReservationProvider),
        ref.watch(updateRecurringReservationSeriesProvider),
        ref.watch(cancelReservationProvider),
        ref.watch(cancelRecurringReservationSeriesProvider),
        ref.watch(getCurrentUserIdProvider),
      );
    });
