import 'dart:developer' as developer;

import '../entities/recurring_reservation_series_request.dart';
import '../entities/recurring_reservation_series_result.dart';
import '../entities/reservation.dart';
import '../entities/reservation_draft.dart';
import '../repositories/reservation_repository.dart';

class UpdateRecurringReservationSeries {
  UpdateRecurringReservationSeries(this._repository);

  final ReservationRepository _repository;

  Future<RecurringReservationSeriesResult> call({
    required String clientId,
    required Reservation reservation,
    required ReservationDraft draft,
  }) {
    final recurring = draft.recurringSeries;
    final recurrence = reservation.recurrence;
    if (recurring == null ||
        recurrence == null ||
        draft.pickup == null ||
        draft.destination == null ||
        draft.transportType == null) {
      throw ArgumentError('Rascunho recorrente inválido para atualização.');
    }

    final normalizedDaysOfWeek = _normalizeDaysOfWeek(
      recurring.daysOfWeek,
      fallbackWeekday: draft.scheduledAt.weekday,
    );
    final normalizedReminderOffsets = _normalizeReminderOffsets(
      recurring.reminderOffsetsMinutes,
    );

    final request = RecurringReservationSeriesRequest(
      seriesId: recurrence.seriesId,
      seriesName: recurring.name,
      timeZone: recurring.timeZone,
      localTime: _formatLocalTime(draft.scheduledAt),
      startDateLocal: _formatLocalDate(draft.scheduledAt),
      endDateLocal: _formatLocalDate(recurring.endDate),
      daysOfWeek: normalizedDaysOfWeek,
      pickup: draft.pickup!,
      destination: draft.destination!,
      transportType: draft.transportType!,
      reminderOffsetsMinutes: normalizedReminderOffsets,
      notifyAtStart: recurring.notifyAtStart,
      idempotencyKey: _buildIdempotencyKey(
        clientId: clientId,
        seriesId: recurrence.seriesId,
        seriesName: recurring.name,
        startDateLocal: _formatLocalDate(draft.scheduledAt),
        endDateLocal: _formatLocalDate(recurring.endDate),
        daysOfWeek: normalizedDaysOfWeek,
        localTime: _formatLocalTime(draft.scheduledAt),
        pickupAddress: draft.pickup!.address,
        destinationAddress: draft.destination!.address,
        transportTypeId: draft.transportType!.id,
        reminderOffsetsMinutes: normalizedReminderOffsets,
        notifyAtStart: recurring.notifyAtStart,
      ),
    );

    developer.log(
      'A atualizar série recorrente ${recurrence.seriesId} para cliente $clientId.',
      name: 'UpdateRecurringReservationSeries',
    );

    return _repository.updateRecurringReservationSeries(request: request);
  }

  String _formatLocalDate(DateTime value) {
    final local = value.toLocal();
    final year = local.year.toString().padLeft(4, '0');
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String _formatLocalTime(DateTime value) {
    final local = value.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _buildIdempotencyKey({
    required String clientId,
    required String seriesId,
    required String seriesName,
    required String startDateLocal,
    required String endDateLocal,
    required List<int> daysOfWeek,
    required String localTime,
    required String pickupAddress,
    required String destinationAddress,
    required String transportTypeId,
    required List<int> reminderOffsetsMinutes,
    required bool notifyAtStart,
  }) {
    final normalized = [
      'update',
      clientId,
      seriesId,
      seriesName.trim().toLowerCase(),
      startDateLocal,
      endDateLocal,
      daysOfWeek.join(','),
      localTime,
      pickupAddress.trim().toLowerCase(),
      destinationAddress.trim().toLowerCase(),
      transportTypeId.trim().toLowerCase(),
      reminderOffsetsMinutes.join(','),
      if (notifyAtStart) 'start_yes' else 'start_no',
    ].join('|');
    final compact = normalized.replaceAll(RegExp(r'\s+'), '_');
    return compact.length <= 120 ? compact : compact.substring(0, 120);
  }

  List<int> _normalizeDaysOfWeek(
    List<int> input, {
    required int fallbackWeekday,
  }) {
    final normalized =
        input.where((item) => item >= 1 && item <= 7).toSet().toList()..sort();
    if (normalized.isEmpty) {
      return <int>[fallbackWeekday];
    }
    return normalized;
  }

  List<int> _normalizeReminderOffsets(List<int> input) {
    final normalized =
        input.where((item) => item >= 1 && item <= 180).toSet().toList()
          ..sort((a, b) => b.compareTo(a));
    if (normalized.isEmpty) {
      return const <int>[30];
    }
    if (normalized.length > 5) {
      return normalized.take(5).toList();
    }
    return normalized;
  }
}
