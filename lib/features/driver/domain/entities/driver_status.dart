class DriverStatus {
  final bool isAvailable;
  final bool? isActive;
  final bool? availabilityEnabled;
  final String? vehicleId;
  final DateTime? lastSeenAt;
  final String? currentTripId;
  final bool? isBusy;

  const DriverStatus({
    required this.isAvailable,
    this.isActive,
    this.availabilityEnabled,
    this.vehicleId,
    this.lastSeenAt,
    this.currentTripId,
    this.isBusy,
  });
}
