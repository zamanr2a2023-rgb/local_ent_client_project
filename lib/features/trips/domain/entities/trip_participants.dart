class TripParticipants {
  final String clientId;
  final String? driverId;
  final String? vehicleId;

  const TripParticipants({
    required this.clientId,
    this.driverId,
    this.vehicleId,
  });
}
