import '../../../../core/domain/value_objects/money.dart';
import '../../../trips/domain/entities/trip_location.dart';
import 'trip_package.dart';

enum TripPackageBookingMode { oneWay, roundTrip }

enum TripPackageBookingStatus {
  confirmed,
  partiallyUsed,
  partiallyCancelled,
  completed,
  cancelled,
  opsException,
}

enum TripPackageRefundStatus { none, partial, full }

class TripPackageBooking {
  const TripPackageBooking({
    required this.id,
    required this.clientId,
    required this.packageId,
    required this.packageSnapshot,
    required this.pickup,
    required this.outboundPickupAt,
    required this.mode,
    required this.status,
    required this.refundStatus,
    required this.chargedAmount,
    required this.refundedAmount,
    this.returnPickupAt,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String clientId;
  final String packageId;
  final TripPackage packageSnapshot;
  final TripLocation pickup;
  final DateTime outboundPickupAt;
  final DateTime? returnPickupAt;
  final TripPackageBookingMode mode;
  final TripPackageBookingStatus status;
  final TripPackageRefundStatus refundStatus;
  final Money chargedAmount;
  final Money refundedAmount;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}
