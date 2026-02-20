import 'trip_location.dart';
import 'trip_transport_type.dart';
import 'reservation_recurring_series_draft.dart';

class ReservationDraft {
  const ReservationDraft({
    required this.scheduledAt,
    this.pickup,
    this.destination,
    this.transportType,
    this.recurringSeries,
  });

  final DateTime scheduledAt;
  final TripLocation? pickup;
  final TripLocation? destination;
  final TripTransportType? transportType;
  final ReservationRecurringSeriesDraft? recurringSeries;

  ReservationDraft copyWith({
    DateTime? scheduledAt,
    TripLocation? pickup,
    TripLocation? destination,
    TripTransportType? transportType,
    ReservationRecurringSeriesDraft? recurringSeries,
    bool clearRecurringSeries = false,
  }) {
    return ReservationDraft(
      scheduledAt: scheduledAt ?? this.scheduledAt,
      pickup: pickup ?? this.pickup,
      destination: destination ?? this.destination,
      transportType: transportType ?? this.transportType,
      recurringSeries: clearRecurringSeries
          ? null
          : recurringSeries ?? this.recurringSeries,
    );
  }

  bool get isRecurring => recurringSeries != null;
}
