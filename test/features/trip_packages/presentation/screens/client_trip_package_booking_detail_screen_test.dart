import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/features/trip_packages/application/providers/trip_package_domain_providers.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_booking.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_booking_request.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_cancellation.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_delete_result.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_departure.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_departure_snapshot.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_departure_status.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_draft.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_meeting_point.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_meeting_point_mode.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_meeting_point_status.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_slot_definition.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_snapshot.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_weekday.dart';
import 'package:local_transport/features/trip_packages/domain/repositories/trip_package_repository.dart';
import 'package:local_transport/features/trip_packages/presentation/screens/client_trip_package_booking_detail_screen.dart';
import 'package:local_transport/features/trips/domain/entities/trip_location.dart';
import 'package:local_transport/core/domain/value_objects/money.dart';
import 'package:local_transport/l10n/app_localizations.dart';

void main() {
  group('ClientTripPackageBookingDetailScreen', () {
    testWidgets(
      'shows live meeting point and cancel action when self-cancel is allowed',
      (tester) async {
        final repository = _FakeTripPackageRepository(
          booking: _buildBooking(
            cutoffAt: DateTime.now().add(const Duration(hours: 4)),
          ),
          departure: _buildDeparture(
            meetingPointLabel: 'Praia do Tarrafal',
            meetingPointStatus: TripPackageMeetingPointStatus.published,
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              tripPackageRepositoryProvider.overrideWithValue(repository),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const ClientTripPackageBookingDetailScreen(
                bookingId: 'booking-1',
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(
          find.text('Praia do Tarrafal', skipOffstage: false),
          findsOneWidget,
        );
        expect(
          find.text('Cancelar reserva', skipOffstage: false),
          findsOneWidget,
        );
      },
    );

    testWidgets('hides cancel action after the self-cancel cutoff', (
      tester,
    ) async {
      final repository = _FakeTripPackageRepository(
        booking: _buildBooking(
          cutoffAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
        departure: _buildDeparture(
          meetingPointLabel: null,
          meetingPointStatus: TripPackageMeetingPointStatus.pending,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            tripPackageRepositoryProvider.overrideWithValue(repository),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ClientTripPackageBookingDetailScreen(
              bookingId: 'booking-1',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('Cancelar reserva', skipOffstage: false),
        findsNothing,
      );
      expect(
        find.text(
          'Esta reserva ja nao pode ser cancelada pelo cliente.',
          skipOffstage: false,
        ),
        findsOneWidget,
      );
    });
  });
}

class _FakeTripPackageRepository implements TripPackageRepository {
  _FakeTripPackageRepository({
    required this.booking,
    required this.departure,
  });

  final TripPackageBooking booking;
  final TripPackageDeparture departure;

  @override
  Stream<List<TripPackage>> watchManagementPackages() =>
      const Stream<List<TripPackage>>.empty();

  @override
  Stream<List<TripPackage>> watchActivePackages() =>
      const Stream<List<TripPackage>>.empty();

  @override
  Stream<TripPackage?> watchPackage(String packageId) =>
      const Stream<TripPackage?>.empty();

  @override
  Stream<TripPackageDeparture?> watchDeparture(String departureId) =>
      Stream<TripPackageDeparture?>.value(departure);

  @override
  Stream<List<TripPackageDeparture>> watchClientDeparturesForPackage(
    String packageId,
  ) => const Stream<List<TripPackageDeparture>>.empty();

  @override
  Stream<List<TripPackageDeparture>> watchManagementDeparturesForPackage(
    String packageId,
  ) => const Stream<List<TripPackageDeparture>>.empty();

  @override
  Stream<List<TripPackageBooking>> watchClientBookings(String clientId) =>
      const Stream<List<TripPackageBooking>>.empty();

  @override
  Stream<TripPackageBooking?> watchBooking(String bookingId) =>
      Stream<TripPackageBooking?>.value(booking);

  @override
  Future<String> savePackage(TripPackageDraft draft) async => 'package-1';

  @override
  Future<void> archivePackage(String packageId) async {}

  @override
  Future<TripPackageDeleteResult> deletePackage(String packageId) async =>
      const TripPackageDeleteResult.empty();

  @override
  Future<void> cancelDeparture(String departureId) async {}

  @override
  Future<void> publishDepartureMeetingPoint({
    required String departureId,
    required String label,
    double? latitude,
    double? longitude,
  }) async {}

  @override
  Future<String> confirmBooking(TripPackageBookingRequest request) async =>
      'booking-1';

  @override
  Future<void> cancelBooking(String bookingId) async {}
}

TripPackageBooking _buildBooking({
  required DateTime cutoffAt,
}) {
  return TripPackageBooking(
    id: 'booking-1',
    clientId: 'client-1',
    packageId: 'package-1',
    departureId: 'departure-1',
    packageSnapshot: _buildPackageSnapshot(),
    departureSnapshot: TripPackageDepartureSnapshot(
      departureId: 'departure-1',
      timeZone: 'Atlantic/Cape_Verde',
      localDayKey: '2026-04-10',
      slotId: 'morning',
      slotLabel: '08:00-12:00',
      startsAt: DateTime(2026, 4, 10, 8),
      endsAt: DateTime(2026, 4, 10, 12),
      bookingClosesAt: cutoffAt,
      minimumConfirmedSeatsDeadlineAt: cutoffAt,
      reminderAt: DateTime(2026, 4, 10, 5),
      seatsTotal: 10,
      minimumConfirmedSeats: 4,
      meetingPointStatus: TripPackageMeetingPointStatus.pending,
    ),
    seatCount: 2,
    pricePerSeat: const Money(
      amountMinor: 2500,
      currency: CurrencyCode.eur,
    ),
    status: TripPackageBookingStatus.confirmed,
    refundStatus: TripPackageRefundStatus.none,
    chargedAmount: const Money(
      amountMinor: 5000,
      currency: CurrencyCode.eur,
    ),
    refundedAmount: const Money(
      amountMinor: 0,
      currency: CurrencyCode.eur,
    ),
  );
}

TripPackageDeparture _buildDeparture({
  required String? meetingPointLabel,
  required TripPackageMeetingPointStatus meetingPointStatus,
}) {
  return TripPackageDeparture(
    id: 'departure-1',
    packageId: 'package-1',
    templateSnapshotVersion: 3,
    templateSnapshot: _buildPackageSnapshot(),
    timeZone: 'Atlantic/Cape_Verde',
    localDayKey: '2026-04-10',
    slotId: 'morning',
    slotLabel: '08:00-12:00',
    startsAt: DateTime(2026, 4, 10, 8),
    endsAt: DateTime(2026, 4, 10, 12),
    bookingClosesAt: DateTime(2026, 4, 9, 8),
    minimumConfirmedSeatsDeadlineAt: DateTime(2026, 4, 9, 8),
    reminderAt: DateTime(2026, 4, 10, 5),
    status: TripPackageDepartureStatus.scheduled,
    seatsTotal: 10,
    seatsBooked: 4,
    seatsRemaining: 6,
    minimumConfirmedSeats: 4,
    meetingPointStatus: meetingPointStatus,
    meetingPoint: meetingPointLabel == null
        ? null
        : TripPackageMeetingPoint(
            label: meetingPointLabel,
            location: const TripLocation(
              latitude: 15.276,
              longitude: -23.752,
              address: 'Tarrafal',
            ),
          ),
    cancellation: const TripPackageCancellation(reasonCode: 'none'),
  );
}

TripPackageSnapshot _buildPackageSnapshot() {
  return const TripPackageSnapshot(
    packageId: 'package-1',
    snapshotVersion: 3,
    name: 'Tarrafal',
    photoUrl: 'https://example.com/tarrafal.jpg',
    destinationLabel: 'Tarrafal',
    description: 'Praia e lazer.',
    experience: 'Relaxamento na praia.',
    activities: 'Banhos de mar.',
    includesText: 'Transporte.',
    excludesText: 'Alimentacao.',
    recommendationsText: 'Levar toalha.',
    bookingAdvice: 'Reservar cedo.',
    timeZone: 'Atlantic/Cape_Verde',
    operatingWeekdays: <TripPackageWeekday>[
      TripPackageWeekday.saturday,
      TripPackageWeekday.sunday,
    ],
    slotDefinitions: <TripPackageSlotDefinition>[
      TripPackageSlotDefinition(
        slotId: 'morning',
        label: '08:00-12:00',
        startMinutesLocal: 480,
        endMinutesLocal: 720,
      ),
    ],
    pricePerSeat: Money(amountMinor: 2500, currency: CurrencyCode.eur),
    defaultSeatsTotal: 10,
    defaultMinimumConfirmedSeats: 4,
    minimumConfirmedSeatsDeadlineOffsetMinutes: 1440,
    defaultReminderOffsetMinutes: 180,
    meetingPointMode: TripPackageMeetingPointMode.definedLater,
  );
}
