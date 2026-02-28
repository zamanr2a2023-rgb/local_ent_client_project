import 'trip_location.dart';
import 'trip_transport_type.dart';

class RecurringReservationSeriesRequest {
  const RecurringReservationSeriesRequest({
    this.seriesId,
    required this.seriesName,
    required this.timeZone,
    required this.localTime,
    required this.startDateLocal,
    required this.endDateLocal,
    required this.daysOfWeek,
    required this.pickup,
    required this.destination,
    required this.transportType,
    required this.reminderOffsetsMinutes,
    required this.notifyAtStart,
    required this.idempotencyKey,
  });

  final String? seriesId;
  final String seriesName;
  final String timeZone;
  final String localTime;
  final String startDateLocal;
  final String endDateLocal;
  final List<int> daysOfWeek;
  final TripLocation pickup;
  final TripLocation destination;
  final TripTransportType transportType;
  final List<int> reminderOffsetsMinutes;
  final bool notifyAtStart;
  final String idempotencyKey;
}
