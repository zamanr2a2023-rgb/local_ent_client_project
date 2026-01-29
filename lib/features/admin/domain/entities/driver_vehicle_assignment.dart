class DriverVehicleAssignment {
  final String driverId;
  final String vehicleId;
  final DateTime? updatedAt;

  const DriverVehicleAssignment({
    required this.driverId,
    required this.vehicleId,
    this.updatedAt,
  });
}
