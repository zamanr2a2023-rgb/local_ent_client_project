import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/domain/value_objects/money.dart';
import '../../../trips/domain/entities/trip_location.dart';
import '../../../trips/domain/entities/trip_transport_type.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_booking.dart';
import '../../domain/entities/trip_package_booking_leg.dart';

class TripPackageBookingFirestoreMapper {
  const TripPackageBookingFirestoreMapper();

  TripPackageBooking fromBookingJson(
    Map<String, dynamic> json, {
    required String id,
  }) {
    return TripPackageBooking(
      id: id,
      clientId: (json['clientId'] as String? ?? '').trim(),
      packageId: (json['packageId'] as String? ?? '').trim(),
      packageSnapshot: _mapPackageSnapshot(json['packageSnapshot']),
      pickup: _mapLocation(json['pickup']),
      outboundPickupAt:
          _mapDate(json['outboundPickupAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      returnPickupAt: _mapDate(json['returnPickupAt']),
      mode: _mapMode(json['mode'] as String?),
      status: _mapBookingStatus(json['status'] as String?),
      refundStatus: _mapRefundStatus(json['refundStatus'] as String?),
      chargedAmount: Money.fromJson(
        json['chargedAmount'],
        fieldName: 'tripPackageBookings.chargedAmount',
      ),
      refundedAmount: Money.fromJson(
        json['refundedAmount'],
        fieldName: 'tripPackageBookings.refundedAmount',
      ),
      createdAt: _mapDate(json['createdAt']),
      updatedAt: _mapDate(json['updatedAt']),
    );
  }

  TripPackageBookingLeg fromLegJson(
    Map<String, dynamic> json, {
    required String id,
  }) {
    return TripPackageBookingLeg(
      id: id,
      legType: _mapLegType(json['legType'] as String?),
      status: _mapLegStatus(json['status'] as String?),
      pickupAt:
          _mapDate(json['pickupAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      pickup: _mapLocation(json['pickup']),
      dropoff: _mapLocation(json['dropoff']),
      transportType: _mapTransportType(json['transportType']),
      assignedDriverId: (json['assignedDriverId'] as String? ?? '').trim(),
      vehicleId: (json['vehicleId'] as String? ?? '').trim(),
      activationAt:
          _mapDate(json['activationAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      tripId: (json['tripId'] as String?)?.trim(),
      updatedAt: _mapDate(json['updatedAt']),
    );
  }

  TripPackage _mapPackageSnapshot(Object? value) {
    final map = _asMap(value);
    return TripPackage(
      id: (map['packageId'] as String? ?? '').trim(),
      name: (map['name'] as String? ?? '').trim(),
      description: (map['description'] as String? ?? '').trim(),
      photoUrl: (map['photoUrl'] as String? ?? '').trim(),
      destination: _mapLocation(map['destination']),
      transportType: _mapTransportType(map['transportType']),
      oneWayPrice: Money.fromJson(
        map['oneWayPrice'],
        fieldName: 'tripPackageBookings.packageSnapshot.oneWayPrice',
      ),
      roundTripPrice: Money.fromJson(
        map['roundTripPrice'],
        fieldName: 'tripPackageBookings.packageSnapshot.roundTripPrice',
      ),
      isActive: true,
      minimumLeadTimeMinutes:
          (map['minimumLeadTimeMinutes'] as num?)?.toInt() ?? 15,
      minimumReturnGapMinutes:
          (map['minimumReturnGapMinutes'] as num?)?.toInt() ?? 30,
      activationLeadTimeMinutes:
          (map['activationLeadTimeMinutes'] as num?)?.toInt() ?? 15,
      snapshotVersion: (map['packageSnapshotVersion'] as num?)?.toInt() ?? 1,
      checkoutCopy: (map['checkoutCopy'] as String? ?? '').trim(),
    );
  }

  TripPackageBookingMode _mapMode(String? value) {
    switch (value) {
      case 'roundTrip':
        return TripPackageBookingMode.roundTrip;
      case 'oneWay':
      default:
        return TripPackageBookingMode.oneWay;
    }
  }

  TripPackageBookingStatus _mapBookingStatus(String? value) {
    switch (value) {
      case 'partiallyUsed':
        return TripPackageBookingStatus.partiallyUsed;
      case 'partiallyCancelled':
        return TripPackageBookingStatus.partiallyCancelled;
      case 'completed':
        return TripPackageBookingStatus.completed;
      case 'cancelled':
        return TripPackageBookingStatus.cancelled;
      case 'opsException':
        return TripPackageBookingStatus.opsException;
      case 'confirmed':
      default:
        return TripPackageBookingStatus.confirmed;
    }
  }

  TripPackageRefundStatus _mapRefundStatus(String? value) {
    switch (value) {
      case 'partial':
        return TripPackageRefundStatus.partial;
      case 'full':
        return TripPackageRefundStatus.full;
      case 'none':
      default:
        return TripPackageRefundStatus.none;
    }
  }

  TripPackageLegType _mapLegType(String? value) {
    return value == 'return'
        ? TripPackageLegType.returnLeg
        : TripPackageLegType.outbound;
  }

  TripPackageLegStatus _mapLegStatus(String? value) {
    switch (value) {
      case 'activating':
        return TripPackageLegStatus.activating;
      case 'tripCreated':
        return TripPackageLegStatus.tripCreated;
      case 'cancelled':
        return TripPackageLegStatus.cancelled;
      case 'completed':
        return TripPackageLegStatus.completed;
      case 'opsException':
        return TripPackageLegStatus.opsException;
      case 'reserved':
      default:
        return TripPackageLegStatus.reserved;
    }
  }

  TripLocation _mapLocation(Object? value) {
    final map = _asMap(value);
    return TripLocation(
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      address: (map['address'] as String? ?? '').trim(),
    );
  }

  TripTransportType _mapTransportType(Object? value) {
    final map = _asMap(value);
    return TripTransportType(
      id: (map['id'] as String? ?? '').trim(),
      name: (map['name'] as String? ?? '').trim(),
    );
  }

  DateTime? _mapDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    return null;
  }

  Map<String, dynamic> _asMap(Object? value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return const <String, dynamic>{};
  }
}
