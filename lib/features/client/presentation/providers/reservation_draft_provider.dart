import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/value_objects/reminder_offset_policy.dart';
import '../../../trips/domain/entities/reservation.dart';
import '../../../trips/domain/entities/reservation_draft.dart';
import '../../../trips/domain/entities/reservation_recurring_series_draft.dart';
import '../../../trips/domain/entities/trip_location.dart';
import '../../../trips/domain/entities/trip_transport_type.dart';
import '../../domain/entities/place_details.dart';
import '../../domain/entities/transport_type.dart';

const _defaultRecurringSeriesName = 'Reserva recorrente';
const _defaultRecurringTimeZone = 'Europe/Lisbon';
const _defaultRecurringDurationDays = 90;
const _defaultReminderOffsets = <int>[
  ReminderOffsetPolicy.defaultRecurringReservationOffsetMinutes,
];
const _maxReminderOffsets = ReminderOffsetPolicy.maxOffsetsPerEntity;

class ReservationDraftController extends StateNotifier<ReservationDraft?> {
  ReservationDraftController()
    : super(ReservationDraft(scheduledAt: DateTime.now()));

  void updateScheduledAt(DateTime scheduledAt) {
    final current = state;
    if (current == null) {
      return;
    }
    state = current.copyWith(scheduledAt: scheduledAt);
    developer.log(
      'Horário da reserva atualizado para $scheduledAt.',
      name: 'ReservationDraftController',
    );
  }

  void setRecurringEnabled(bool enabled) {
    final current = state;
    if (current == null) {
      return;
    }
    if (!enabled) {
      state = current.copyWith(clearRecurringSeries: true);
      developer.log(
        'Modo recorrente desativado no rascunho.',
        name: 'ReservationDraftController',
      );
      return;
    }
    if (current.recurringSeries != null) {
      return;
    }
    final scheduledAtLocal = current.scheduledAt.toLocal();
    final recurringDraft = ReservationRecurringSeriesDraft(
      name: _defaultRecurringSeriesName,
      timeZone: _defaultRecurringTimeZone,
      daysOfWeek: <int>[scheduledAtLocal.weekday],
      endDate: DateTime(
        scheduledAtLocal.year,
        scheduledAtLocal.month,
        scheduledAtLocal.day,
      ).add(const Duration(days: _defaultRecurringDurationDays)),
      reminderOffsetsMinutes: _defaultReminderOffsets,
      notifyAtStart: true,
    );
    state = current.copyWith(recurringSeries: recurringDraft);
    developer.log(
      'Modo recorrente ativado no rascunho.',
      name: 'ReservationDraftController',
    );
  }

  void updateRecurringName(String name) {
    final current = state;
    final recurring = current?.recurringSeries;
    if (current == null || recurring == null) {
      return;
    }
    state = current.copyWith(
      recurringSeries: recurring.copyWith(name: name.trim()),
    );
  }

  void updateRecurringEndDate(DateTime endDate) {
    final current = state;
    final recurring = current?.recurringSeries;
    if (current == null || recurring == null) {
      return;
    }
    final normalized = DateTime(endDate.year, endDate.month, endDate.day);
    state = current.copyWith(
      recurringSeries: recurring.copyWith(endDate: normalized),
    );
  }

  void toggleRecurringDayOfWeek(int weekday) {
    if (weekday < 1 || weekday > 7) {
      return;
    }
    final current = state;
    final recurring = current?.recurringSeries;
    if (current == null || recurring == null) {
      return;
    }
    final days = <int>{...recurring.daysOfWeek};
    if (days.contains(weekday)) {
      if (days.length == 1) {
        return;
      }
      days.remove(weekday);
    } else {
      days.add(weekday);
    }
    final sorted = days.toList()..sort();
    state = current.copyWith(
      recurringSeries: recurring.copyWith(daysOfWeek: sorted),
    );
  }

  void toggleRecurringReminderOffset(int offsetMinutes) {
    if (!ReminderOffsetPolicy.isWriteOffsetAllowed(offsetMinutes)) {
      return;
    }
    final current = state;
    final recurring = current?.recurringSeries;
    if (current == null || recurring == null) {
      return;
    }
    final offsets = <int>{...recurring.reminderOffsetsMinutes};
    if (offsets.contains(offsetMinutes)) {
      if (offsets.length == 1) {
        return;
      }
      offsets.remove(offsetMinutes);
    } else {
      offsets.add(offsetMinutes);
    }
    final sorted = offsets.toList()..sort((a, b) => b.compareTo(a));
    final capped = sorted.take(_maxReminderOffsets).toList();
    state = current.copyWith(
      recurringSeries: recurring.copyWith(reminderOffsetsMinutes: capped),
    );
  }

  void removeRecurringReminderOffset(int offsetMinutes) {
    final current = state;
    final recurring = current?.recurringSeries;
    if (current == null || recurring == null) {
      return;
    }
    final offsets = <int>{...recurring.reminderOffsetsMinutes};
    if (!offsets.contains(offsetMinutes)) {
      return;
    }
    if (offsets.length == 1) {
      state = current.copyWith(
        recurringSeries: recurring.copyWith(
          reminderOffsetsMinutes: _defaultReminderOffsets,
        ),
      );
      return;
    }
    offsets.remove(offsetMinutes);
    final sorted = offsets.toList()..sort((a, b) => b.compareTo(a));
    state = current.copyWith(
      recurringSeries: recurring.copyWith(reminderOffsetsMinutes: sorted),
    );
  }

  void updateRecurringNotifyAtStart(bool enabled) {
    final current = state;
    final recurring = current?.recurringSeries;
    if (current == null || recurring == null) {
      return;
    }
    state = current.copyWith(
      recurringSeries: recurring.copyWith(notifyAtStart: enabled),
    );
  }

  void updatePickup(PlaceDetails place) {
    final current = state;
    if (current == null) {
      return;
    }
    state = current.copyWith(
      pickup: TripLocation(
        latitude: place.latitude,
        longitude: place.longitude,
        address: place.formattedAddress,
      ),
    );
    developer.log(
      'Recolha da reserva atualizada para ${place.formattedAddress}.',
      name: 'ReservationDraftController',
    );
  }

  void updateDestination(PlaceDetails place) {
    final current = state;
    if (current == null) {
      return;
    }
    state = current.copyWith(
      destination: TripLocation(
        latitude: place.latitude,
        longitude: place.longitude,
        address: place.formattedAddress,
      ),
    );
    developer.log(
      'Destino da reserva atualizado para ${place.formattedAddress}.',
      name: 'ReservationDraftController',
    );
  }

  void updateTransportType(TransportType type) {
    final current = state;
    if (current == null) {
      return;
    }
    state = current.copyWith(
      transportType: TripTransportType(id: type.id, name: type.name),
    );
    developer.log(
      'Tipo de transporte da reserva atualizado para ${type.name}.',
      name: 'ReservationDraftController',
    );
  }

  void loadFromReservation(Reservation reservation) {
    final recurrence = reservation.recurrence;
    ReservationRecurringSeriesDraft? recurringSeries;
    if (recurrence != null) {
      final endDate =
          _parseLocalDate(recurrence.endDateLocal) ??
          DateTime(
            reservation.scheduledAt.year,
            reservation.scheduledAt.month,
            reservation.scheduledAt.day,
          ).add(const Duration(days: _defaultRecurringDurationDays));
      final daysOfWeek = recurrence.daysOfWeek.isNotEmpty
          ? recurrence.daysOfWeek
          : <int>[reservation.scheduledAt.weekday];
      final reminderOffsets = recurrence.reminderOffsetsMinutes.isNotEmpty
          ? recurrence.reminderOffsetsMinutes
          : _defaultReminderOffsets;
      recurringSeries = ReservationRecurringSeriesDraft(
        seriesId: recurrence.seriesId,
        name: recurrence.seriesName,
        timeZone: recurrence.timeZone,
        daysOfWeek: daysOfWeek.toSet().toList()..sort(),
        endDate: DateTime(endDate.year, endDate.month, endDate.day),
        reminderOffsetsMinutes: reminderOffsets.toSet().toList()
          ..sort((a, b) => b.compareTo(a)),
        notifyAtStart: recurrence.notifyAtStart,
      );
    }
    state = ReservationDraft(
      scheduledAt: reservation.scheduledAt,
      pickup: reservation.pickup,
      destination: reservation.destination,
      transportType: reservation.transportType,
      recurringSeries: recurringSeries,
    );
    developer.log(
      'Rascunho de reserva carregado (${reservation.id}).',
      name: 'ReservationDraftController',
    );
  }

  void clear() {
    state = ReservationDraft(scheduledAt: DateTime.now());
    developer.log(
      'Rascunho de reserva limpo.',
      name: 'ReservationDraftController',
    );
  }

  DateTime? _parseLocalDate(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    final parts = value.split('-');
    if (parts.length != 3) {
      return null;
    }
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) {
      return null;
    }
    return DateTime(year, month, day);
  }
}

final reservationDraftProvider =
    StateNotifierProvider.autoDispose<
      ReservationDraftController,
      ReservationDraft?
    >((ref) {
      return ReservationDraftController();
    });
