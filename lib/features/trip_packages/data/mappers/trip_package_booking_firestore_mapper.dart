import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/domain/value_objects/money.dart';
import '../../domain/entities/trip_package_cancellation.dart';
import '../../domain/entities/trip_package_booking.dart';
import '../mappers/trip_package_firestore_mapper.dart';

class TripPackageBookingFirestoreMapper {
  const TripPackageBookingFirestoreMapper({
    this.packageMapper = const TripPackageFirestoreMapper(),
  });

  final TripPackageFirestoreMapper packageMapper;

  TripPackageBooking fromBookingJson(
    Map<String, dynamic> json, {
    required String id,
  }) {
    return TripPackageBooking(
      id: id,
      clientId: (json['clientId'] as String? ?? '').trim(),
      packageId: (json['packageId'] as String? ?? '').trim(),
      departureId: (json['departureId'] as String? ?? '').trim(),
      packageSnapshot: packageMapper.snapshotFromJson(json['packageSnapshot']),
      departureSnapshot: packageMapper.departureSnapshotFromJson(
        json['departureSnapshot'],
      ),
      seatCount: (json['seatCount'] as num?)?.toInt() ?? 0,
      pricePerSeat: Money.fromJson(
        json['pricePerSeat'],
        fieldName: 'tripPackageBookings.pricePerSeat',
      ),
      status: _mapStatus(json['status'] as String?),
      refundStatus: _mapRefundStatus(json['refundStatus'] as String?),
      chargedAmount: Money.fromJson(
        json['chargedAmount'],
        fieldName: 'tripPackageBookings.chargedAmount',
      ),
      refundedAmount: Money.fromJson(
        json['refundedAmount'],
        fieldName: 'tripPackageBookings.refundedAmount',
      ),
      cancellation: _readCancellation(json['cancellation']),
      createdAt: _readDate(json['createdAt']),
      updatedAt: _readDate(json['updatedAt']),
    );
  }

  TripPackageBookingStatus _mapStatus(String? value) {
    switch (value) {
      case 'cancelled':
        return TripPackageBookingStatus.cancelled;
      case 'completed':
        return TripPackageBookingStatus.completed;
      default:
        return TripPackageBookingStatus.confirmed;
    }
  }

  TripPackageRefundStatus _mapRefundStatus(String? value) {
    switch (value) {
      case 'full':
        return TripPackageRefundStatus.full;
      default:
        return TripPackageRefundStatus.none;
    }
  }

  DateTime? _readDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    return null;
  }

  TripPackageCancellation? _readCancellation(Object? value) {
    if (value is! Map) {
      return null;
    }
    final json = Map<String, dynamic>.from(value);
    final reasonCode = (json['reasonCode'] as String? ?? '').trim();
    if (reasonCode.isEmpty) {
      return null;
    }
    return TripPackageCancellation(
      reasonCode: reasonCode,
      cancelledAt: _readDate(json['cancelledAt']),
      cancelledBy: (json['cancelledBy'] as String?)?.trim(),
    );
  }
}
