import 'trip_user_summary.dart';
import 'trip_vehicle_summary.dart';

class TripParticipants {
  final String clientId;
  final String? driverId;
  final String? vehicleId;
  final TripUserSummary? clientSummary;
  final TripUserSummary? driverSummary;
  final TripVehicleSummary? vehicleSummary;

  const TripParticipants({
    required this.clientId,
    this.driverId,
    this.vehicleId,
    this.clientSummary,
    this.driverSummary,
    this.vehicleSummary,
  });
}
