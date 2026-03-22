import '../../../trips/domain/entities/trip_location.dart';
import 'trip_package_booking.dart';

class TripPackageBookingRequest {
  const TripPackageBookingRequest({
    required this.packageId,
    required this.pickup,
    required this.outboundPickupAt,
    required this.mode,
    this.returnPickupAt,
  });

  final String packageId;
  final TripLocation pickup;
  final DateTime outboundPickupAt;
  final TripPackageBookingMode mode;
  final DateTime? returnPickupAt;
}
