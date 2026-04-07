import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/domain/value_objects/money.dart';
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
      clientId: _readString(json, 'clientId'),
      packageId: _readString(json, 'packageId'),
      reservationId: _readString(json, 'reservationId'),
      tripId: _readNullableString(json, 'tripId'),
      assignedDriverId: _readNullableString(json, 'assignedDriverId'),
      assignedVehicleId: _readNullableString(json, 'assignedVehicleId'),
      assignmentStatus: _mapAssignmentStatus(
        json['assignmentStatus'] as String?,
      ),
      packageSnapshot: packageMapper.snapshotFromJson(json['packageSnapshot']),
      pickup: packageMapper.readLocation(
        json['pickup'],
        fieldName: 'tripPackageBookings.pickup',
      ),
      destinationSnapshot: packageMapper.readLocation(
        json['destinationSnapshot'],
        fieldName: 'tripPackageBookings.destinationSnapshot',
      ),
      scheduledAt: _requireDate(json['scheduledAt'], 'scheduledAt'),
      transportType: packageMapper.transportSnapshotFromJson(
        json['transportType'],
        fieldName: 'tripPackageBookings.transportType',
      ),
      price: Money.fromJson(
        json['price'],
        fieldName: 'tripPackageBookings.price',
      ),
      priceAdjustmentMinor: _readInt(
        json['priceAdjustmentMinor'],
        fallback: 0,
      ),
      clientCancellationClosesAt: _requireDate(
        json['clientCancellationClosesAt'],
        'clientCancellationClosesAt',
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
      assignmentWindowStartsAt: _readDate(json['assignmentWindowStartsAt']),
      nextAssignmentAttemptAt: _readDate(json['nextAssignmentAttemptAt']),
      lastAssignmentAttemptAt: _readDate(json['lastAssignmentAttemptAt']),
      assignmentAttemptsCount: _readInt(
        json['assignmentAttemptsCount'],
        fallback: 0,
      ),
      cancellation: packageMapper.readCancellation(json['cancellation']),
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

  TripPackageBookingAssignmentStatus _mapAssignmentStatus(String? value) {
    switch (value) {
      case 'assigned':
        return TripPackageBookingAssignmentStatus.assigned;
      case 'failed':
        return TripPackageBookingAssignmentStatus.failed;
      default:
        return TripPackageBookingAssignmentStatus.pending;
    }
  }

  String _readString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    throw StateError('$key inválido.');
  }

  String? _readNullableString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String) {
      return null;
    }
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  DateTime _requireDate(Object? value, String fieldName) {
    final date = _readDate(value);
    if (date != null) {
      return date;
    }
    throw StateError('$fieldName inválido.');
  }

  DateTime? _readDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }

  int _readInt(Object? value, {required int fallback}) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.round();
    }
    return fallback;
  }
}
