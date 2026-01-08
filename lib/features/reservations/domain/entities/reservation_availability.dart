class ReservationAvailability {
  const ReservationAvailability({
    required this.driverAvailable,
    required this.vehicleAvailable,
  });

  final bool driverAvailable;
  final bool vehicleAvailable;

  bool get isAvailable => driverAvailable && vehicleAvailable;
}
