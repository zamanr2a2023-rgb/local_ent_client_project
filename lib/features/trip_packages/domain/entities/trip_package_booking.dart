import '../../../../core/domain/value_objects/money.dart';
import 'trip_package_cancellation.dart';
import 'trip_package_departure_snapshot.dart';
import 'trip_package_snapshot.dart';

enum TripPackageBookingStatus {
  confirmed,
  cancelled,
  completed,
}

enum TripPackageRefundStatus {
  none,
  full,
}

class TripPackageBooking {
  const TripPackageBooking({
    required this.id,
    required this.clientId,
    required this.packageId,
    required this.departureId,
    required this.packageSnapshot,
    required this.departureSnapshot,
    required this.seatCount,
    required this.pricePerSeat,
    required this.status,
    required this.refundStatus,
    required this.chargedAmount,
    required this.refundedAmount,
    this.cancellation,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String clientId;
  final String packageId;
  final String departureId;
  final TripPackageSnapshot packageSnapshot;
  final TripPackageDepartureSnapshot departureSnapshot;
  final int seatCount;
  final Money pricePerSeat;
  final TripPackageBookingStatus status;
  final TripPackageRefundStatus refundStatus;
  final Money chargedAmount;
  final Money refundedAmount;
  final TripPackageCancellation? cancellation;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool canSelfCancelAt(DateTime now) {
    return status == TripPackageBookingStatus.confirmed &&
        now.isBefore(departureSnapshot.minimumConfirmedSeatsDeadlineAt);
  }
}
