class SupportTripSnapshot {
  const SupportTripSnapshot({
    this.status,
    this.pickupAddress,
    this.destinationAddress,
    this.transportTypeName,
    this.clientName,
    this.driverName,
    this.vehiclePlate,
    this.requestedAt,
    this.startedAt,
  });

  final String? status;
  final String? pickupAddress;
  final String? destinationAddress;
  final String? transportTypeName;
  final String? clientName;
  final String? driverName;
  final String? vehiclePlate;
  final DateTime? requestedAt;
  final DateTime? startedAt;
}
