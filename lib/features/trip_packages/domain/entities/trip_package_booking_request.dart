import '../../../trips/domain/entities/trip_location.dart';
import 'trip_package_transport_snapshot.dart';

class TripPackageBookingRequest {
  const TripPackageBookingRequest({
    required this.packageId,
    required this.pickup,
    required this.scheduledAt,
    required this.transportType,
    required this.idempotencyKey,
  });

  final String packageId;
  final TripLocation pickup;
  final DateTime scheduledAt;
  final TripPackageTransportSnapshot transportType;
  final String idempotencyKey;
}
