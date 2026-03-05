import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/features/client/presentation/providers/reservation_draft_provider.dart';
import 'package:local_transport/features/trips/domain/entities/reservation.dart';
import 'package:local_transport/features/trips/domain/entities/reservation_recurrence_metadata.dart';
import 'package:local_transport/features/trips/domain/entities/reservation_status.dart';
import 'package:local_transport/features/trips/domain/entities/trip_location.dart';
import 'package:local_transport/features/trips/domain/entities/trip_transport_type.dart';

void main() {
  group('ReservationDraftController reminder offsets', () {
    test('does not add reminder offsets above 60', () {
      final controller = ReservationDraftController();
      controller.setRecurringEnabled(true);

      controller.toggleRecurringReminderOffset(61);

      final recurring = controller.state?.recurringSeries;
      expect(recurring, isNotNull);
      expect(recurring!.reminderOffsetsMinutes, const [30]);
    });

    test('removes legacy reminder offset from loaded reservation draft', () {
      final controller = ReservationDraftController();
      controller.loadFromReservation(
        _buildReservation(reminderOffsetsMinutes: const [120, 30]),
      );

      controller.removeRecurringReminderOffset(120);

      final recurring = controller.state?.recurringSeries;
      expect(recurring, isNotNull);
      expect(recurring!.reminderOffsetsMinutes, const [30]);
    });

    test('replaces single legacy reminder with default when removing', () {
      final controller = ReservationDraftController();
      controller.loadFromReservation(
        _buildReservation(reminderOffsetsMinutes: const [120]),
      );

      controller.removeRecurringReminderOffset(120);

      final recurring = controller.state?.recurringSeries;
      expect(recurring, isNotNull);
      expect(recurring!.reminderOffsetsMinutes, const [30]);
    });
  });
}

Reservation _buildReservation({
  required List<int> reminderOffsetsMinutes,
}) {
  return Reservation(
    id: 'res_1',
    clientId: 'client_1',
    scheduledAt: DateTime(2026, 3, 5, 12, 0),
    status: ReservationStatus.scheduled,
    pickup: const TripLocation(latitude: 14.9, longitude: -23.5, address: 'A'),
    destination: const TripLocation(
      latitude: 14.91,
      longitude: -23.51,
      address: 'B',
    ),
    transportType: const TripTransportType(id: 'standard', name: 'Standard'),
    recurrence: ReservationRecurrenceMetadata(
      seriesId: 'series_1',
      seriesName: 'Série',
      timeZone: 'Europe/Lisbon',
      occurrenceKey: '2026-03-05',
      localDateKey: '2026-03-05',
      localTime: '12:00',
      reminderOffsetsMinutes: reminderOffsetsMinutes,
      notifyAtStart: true,
    ),
  );
}
