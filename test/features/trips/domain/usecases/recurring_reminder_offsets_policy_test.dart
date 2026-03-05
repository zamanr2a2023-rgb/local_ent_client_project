import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/features/trips/domain/entities/recurring_reservation_series_cancel_request.dart';
import 'package:local_transport/features/trips/domain/entities/recurring_reservation_series_request.dart';
import 'package:local_transport/features/trips/domain/entities/recurring_reservation_series_result.dart';
import 'package:local_transport/features/trips/domain/entities/client_reservation_filter.dart';
import 'package:local_transport/features/trips/domain/entities/reservation.dart';
import 'package:local_transport/features/trips/domain/entities/reservation_draft.dart';
import 'package:local_transport/features/trips/domain/entities/reservation_recurrence_metadata.dart';
import 'package:local_transport/features/trips/domain/entities/reservation_recurring_series_draft.dart';
import 'package:local_transport/features/trips/domain/entities/reservation_status.dart';
import 'package:local_transport/features/trips/domain/entities/trip_location.dart';
import 'package:local_transport/features/trips/domain/entities/trip_transport_type.dart';
import 'package:local_transport/features/trips/domain/repositories/reservation_repository.dart';
import 'package:local_transport/features/trips/domain/usecases/create_recurring_reservation_series.dart';
import 'package:local_transport/features/trips/domain/usecases/update_recurring_reservation_series.dart';

void main() {
  group('Recurring reminder offsets policy', () {
    test('create accepts 1..60 and keeps unique descending values', () async {
      final repository = _FakeReservationRepository();
      final useCase = CreateRecurringReservationSeries(repository);

      await useCase(
        clientId: 'client_1',
        draft: _buildDraft(reminderOffsetsMinutes: const [1, 60, 60, 30]),
      );

      expect(
        repository.lastCreateRequest?.reminderOffsetsMinutes,
        const [60, 30, 1],
      );
    });

    test('create applies default when list is empty', () async {
      final repository = _FakeReservationRepository();
      final useCase = CreateRecurringReservationSeries(repository);

      await useCase(
        clientId: 'client_1',
        draft: _buildDraft(reminderOffsetsMinutes: const []),
      );

      expect(repository.lastCreateRequest?.reminderOffsetsMinutes, const [30]);
    });

    test('create rejects reminder offset > 60', () async {
      final repository = _FakeReservationRepository();
      final useCase = CreateRecurringReservationSeries(repository);

      expect(
        () => useCase(
          clientId: 'client_1',
          draft: _buildDraft(reminderOffsetsMinutes: const [61]),
        ),
        throwsArgumentError,
      );
    });

    test('update rejects more than 5 unique reminder offsets', () async {
      final repository = _FakeReservationRepository();
      final useCase = UpdateRecurringReservationSeries(repository);

      expect(
        () => useCase(
          clientId: 'client_1',
          reservation: _buildRecurringReservation(),
          draft: _buildDraft(
            reminderOffsetsMinutes: const [60, 50, 40, 30, 20, 10],
          ),
        ),
        throwsArgumentError,
      );
    });
  });
}

ReservationDraft _buildDraft({
  required List<int> reminderOffsetsMinutes,
}) {
  return ReservationDraft(
    scheduledAt: DateTime(2026, 3, 5, 10, 30),
    pickup: const TripLocation(latitude: 14.9, longitude: -23.5, address: 'A'),
    destination: const TripLocation(
      latitude: 14.91,
      longitude: -23.51,
      address: 'B',
    ),
    transportType: const TripTransportType(id: 'standard', name: 'Standard'),
    recurringSeries: ReservationRecurringSeriesDraft(
      name: 'Série',
      timeZone: 'Europe/Lisbon',
      daysOfWeek: const [1, 3, 5],
      endDate: DateTime(2026, 4, 1),
      reminderOffsetsMinutes: reminderOffsetsMinutes,
      notifyAtStart: true,
    ),
  );
}

Reservation _buildRecurringReservation() {
  return Reservation(
    id: 'res_1',
    clientId: 'client_1',
    scheduledAt: DateTime(2026, 3, 5, 10, 30),
    status: ReservationStatus.scheduled,
    pickup: const TripLocation(latitude: 14.9, longitude: -23.5, address: 'A'),
    destination: const TripLocation(
      latitude: 14.91,
      longitude: -23.51,
      address: 'B',
    ),
    transportType: const TripTransportType(id: 'standard', name: 'Standard'),
    recurrence: const ReservationRecurrenceMetadata(
      seriesId: 'series_1',
      seriesName: 'Série',
      timeZone: 'Europe/Lisbon',
      occurrenceKey: '2026-03-05',
      localDateKey: '2026-03-05',
      localTime: '10:30',
      reminderOffsetsMinutes: [30],
      notifyAtStart: true,
    ),
  );
}

class _FakeReservationRepository implements ReservationRepository {
  RecurringReservationSeriesRequest? lastCreateRequest;
  RecurringReservationSeriesRequest? lastUpdateRequest;

  @override
  Future<RecurringReservationSeriesResult> createRecurringReservationSeries({
    required RecurringReservationSeriesRequest request,
  }) async {
    lastCreateRequest = request;
    return const RecurringReservationSeriesResult(
      seriesId: 'series_1',
      occurrencesCreated: 1,
    );
  }

  @override
  Future<RecurringReservationSeriesResult> updateRecurringReservationSeries({
    required RecurringReservationSeriesRequest request,
  }) async {
    lastUpdateRequest = request;
    return const RecurringReservationSeriesResult(
      seriesId: 'series_1',
      occurrencesCreated: 0,
      occurrencesUpdated: 1,
    );
  }

  @override
  Future<void> createReservation(Reservation reservation) async {}

  @override
  Future<RecurringReservationSeriesResult> cancelRecurringReservationSeries({
    required RecurringReservationSeriesCancelRequest request,
  }) async {
    return const RecurringReservationSeriesResult(
      seriesId: 'series_1',
      occurrencesCreated: 0,
      occurrencesCancelled: 1,
    );
  }

  @override
  Future<Reservation?> fetchReservation(String reservationId) async {
    return null;
  }

  @override
  Future<List<Reservation>> fetchReservationsForClient(
    String clientId, {
    ClientReservationFilter? filter,
  }) async {
    return const <Reservation>[];
  }

  @override
  Future<List<Reservation>> fetchReservationsForDriver({
    required String driverId,
    required DateTime start,
    required DateTime end,
  }) async {
    return const <Reservation>[];
  }

  @override
  Future<void> updateReservation(Reservation reservation) async {}
}
