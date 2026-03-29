import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/features/trip_packages/data/mappers/trip_package_booking_firestore_mapper.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_booking.dart';

void main() {
  group('TripPackageBookingFirestoreMapper', () {
    const mapper = TripPackageBookingFirestoreMapper();

    test('maps a departure-based booking document', () {
      final createdAt = Timestamp.fromDate(DateTime.utc(2026, 4, 10, 9));
      final cutoffAt = Timestamp.fromDate(DateTime.utc(2026, 4, 8, 9));

      final booking = mapper.fromBookingJson(<String, dynamic>{
        'clientId': 'client-1',
        'packageId': 'package-1',
        'departureId': 'departure-1',
        'seatCount': 2,
        'pricePerSeat': <String, dynamic>{
          'amountMinor': 2500,
          'currency': 'EUR',
        },
        'status': 'confirmed',
        'refundStatus': 'none',
        'chargedAmount': <String, dynamic>{
          'amountMinor': 5000,
          'currency': 'EUR',
        },
        'refundedAmount': <String, dynamic>{
          'amountMinor': 0,
          'currency': 'EUR',
        },
        'packageSnapshot': <String, dynamic>{
          'packageId': 'package-1',
          'snapshotVersion': 3,
          'name': 'Tarrafal',
          'photoUrl': 'https://example.com/tarrafal.jpg',
          'destinationLabel': 'Tarrafal',
          'description': 'Praia e lazer.',
          'experience': 'Relaxamento na praia.',
          'activities': 'Banhos de mar.',
          'includesText': 'Transporte.',
          'excludesText': 'Alimentacao.',
          'recommendationsText': 'Levar toalha.',
          'bookingAdvice': 'Reservar cedo.',
          'timeZone': 'Atlantic/Cape_Verde',
          'operatingWeekdays': <String>['sat', 'sun'],
          'slotDefinitions': <Map<String, dynamic>>[
            <String, dynamic>{
              'slotId': 'morning',
              'label': 'Manha',
              'startMinutesLocal': 480,
              'endMinutesLocal': 720,
            },
          ],
          'pricePerSeat': <String, dynamic>{
            'amountMinor': 2500,
            'currency': 'EUR',
          },
          'defaultSeatsTotal': 10,
          'defaultMinimumConfirmedSeats': 4,
          'minimumConfirmedSeatsDeadlineOffsetMinutes': 1440,
          'defaultReminderOffsetMinutes': 180,
          'meetingPointMode': 'definedLater',
        },
        'departureSnapshot': <String, dynamic>{
          'departureId': 'departure-1',
          'timeZone': 'Atlantic/Cape_Verde',
          'localDayKey': '2026-04-10',
          'slotId': 'morning',
          'slotLabel': '08:00-12:00',
          'startsAt': createdAt,
          'endsAt': Timestamp.fromDate(DateTime.utc(2026, 4, 10, 13)),
          'bookingClosesAt': cutoffAt,
          'minimumConfirmedSeatsDeadlineAt': cutoffAt,
          'reminderAt': Timestamp.fromDate(DateTime.utc(2026, 4, 10, 6)),
          'seatsTotal': 10,
          'minimumConfirmedSeats': 4,
          'meetingPointStatus': 'pending',
        },
        'cancellation': <String, dynamic>{
          'reasonCode': 'manager_manual',
          'cancelledBy': 'manager-1',
          'cancelledAt': Timestamp.fromDate(DateTime.utc(2026, 4, 9, 17)),
        },
        'createdAt': createdAt,
        'updatedAt': createdAt,
      }, id: 'booking-1');

      expect(booking.id, 'booking-1');
      expect(booking.status, TripPackageBookingStatus.confirmed);
      expect(booking.seatCount, 2);
      expect(booking.packageSnapshot.name, 'Tarrafal');
      expect(booking.departureSnapshot.departureId, 'departure-1');
      expect(booking.cancellation?.reasonCode, 'manager_manual');
      expect(
        booking.departureSnapshot.minimumConfirmedSeatsDeadlineAt.toUtc(),
        DateTime.utc(2026, 4, 8, 9),
      );
    });
  });
}
