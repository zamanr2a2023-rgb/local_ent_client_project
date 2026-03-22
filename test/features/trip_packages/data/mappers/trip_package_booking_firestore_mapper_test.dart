import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/features/trip_packages/data/mappers/trip_package_booking_firestore_mapper.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_booking.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_booking_leg.dart';

void main() {
  const mapper = TripPackageBookingFirestoreMapper();

  group('TripPackageBookingFirestoreMapper', () {
    test('maps booking commercial snapshot and pickup schedule fields', () {
      final booking = mapper.fromBookingJson(_bookingJson(), id: 'booking_1');

      expect(booking.id, 'booking_1');
      expect(booking.clientId, 'client_1');
      expect(booking.packageId, 'package_1');
      expect(booking.mode, TripPackageBookingMode.roundTrip);
      expect(booking.status, TripPackageBookingStatus.partiallyCancelled);
      expect(booking.refundStatus, TripPackageRefundStatus.partial);
      expect(booking.pickup.address, 'Hotel');
      expect(
        booking.outboundPickupAt.isAtSameMomentAs(
          DateTime.utc(2026, 6, 1, 10),
        ),
        isTrue,
      );
      expect(
        booking.returnPickupAt?.isAtSameMomentAs(
          DateTime.utc(2026, 6, 1, 12),
        ),
        isTrue,
      );
      expect(booking.chargedAmount.amountMinor, 4200);
      expect(booking.refundedAmount.amountMinor, 1700);
      expect(booking.packageSnapshot.snapshotVersion, 3);
      expect(
        booking.packageSnapshot.checkoutCopy,
        'Reserva imediata com preço fixo.',
      );
    });

    test('maps booking leg operational mirror fields', () {
      final leg = mapper.fromLegJson(_legJson(), id: 'return');

      expect(leg.id, 'return');
      expect(leg.legType, TripPackageLegType.returnLeg);
      expect(leg.status, TripPackageLegStatus.tripCreated);
      expect(leg.pickup.address, 'Praia central');
      expect(leg.dropoff.address, 'Hotel');
      expect(leg.assignedDriverId, 'driver_2');
      expect(leg.vehicleId, 'vehicle_2');
      expect(
        leg.activationAt.isAtSameMomentAs(
          DateTime.utc(2026, 6, 1, 11, 45),
        ),
        isTrue,
      );
      expect(leg.tripId, 'pkg_booking_1_return');
    });
  });
}

Map<String, dynamic> _bookingJson() {
  return {
    'clientId': 'client_1',
    'packageId': 'package_1',
    'packageSnapshot': {
      'packageId': 'package_1',
      'packageSnapshotVersion': 3,
      'name': 'Pacote Praia',
      'description': 'Ida e volta para a praia.',
      'photoUrl': 'https://example.com/package.jpg',
      'destination': {
        'latitude': 14.91,
        'longitude': -23.52,
        'address': 'Praia central',
      },
      'transportType': {
        'id': 'standard',
        'name': 'Standard',
      },
      'oneWayPrice': {
        'amountMinor': 2500,
        'currency': 'EUR',
      },
      'roundTripPrice': {
        'amountMinor': 4200,
        'currency': 'EUR',
      },
      'minimumLeadTimeMinutes': 15,
      'minimumReturnGapMinutes': 30,
      'activationLeadTimeMinutes': 15,
      'checkoutCopy': 'Reserva imediata com preço fixo.',
    },
    'pickup': {
      'latitude': 14.9,
      'longitude': -23.5,
      'address': 'Hotel',
    },
    'outboundPickupAt': Timestamp.fromDate(DateTime.utc(2026, 6, 1, 10)),
    'returnPickupAt': Timestamp.fromDate(DateTime.utc(2026, 6, 1, 12)),
    'mode': 'roundTrip',
    'status': 'partiallyCancelled',
    'refundStatus': 'partial',
    'chargedAmount': {
      'amountMinor': 4200,
      'currency': 'EUR',
    },
    'refundedAmount': {
      'amountMinor': 1700,
      'currency': 'EUR',
    },
    'createdAt': Timestamp.fromDate(DateTime.utc(2026, 5, 20, 9)),
    'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 5, 21, 10)),
  };
}

Map<String, dynamic> _legJson() {
  return {
    'legType': 'return',
    'status': 'tripCreated',
    'pickupAt': Timestamp.fromDate(DateTime.utc(2026, 6, 1, 12)),
    'pickup': {
      'latitude': 14.91,
      'longitude': -23.52,
      'address': 'Praia central',
    },
    'dropoff': {
      'latitude': 14.9,
      'longitude': -23.5,
      'address': 'Hotel',
    },
    'transportType': {
      'id': 'standard',
      'name': 'Standard',
    },
    'assignedDriverId': 'driver_2',
    'vehicleId': 'vehicle_2',
    'activationAt': Timestamp.fromDate(DateTime.utc(2026, 6, 1, 11, 45)),
    'tripId': 'pkg_booking_1_return',
    'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 6, 1, 11, 46)),
  };
}
