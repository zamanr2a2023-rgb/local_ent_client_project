class TripParticipants {
  final String clientId;
  final String? driverId;
  final String? vehicleId;
  final String? driverPhone;

  const TripParticipants({
    required this.clientId,
    this.driverId,
    this.vehicleId,
    this.driverPhone,
  });
}
