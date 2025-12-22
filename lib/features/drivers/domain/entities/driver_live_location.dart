class DriverLiveLocation {
  const DriverLiveLocation({
    required this.driverId,
    required this.latitude,
    required this.longitude,
    required this.heading,
    required this.lastUpdated,
  });

  final String driverId;
  final double latitude;
  final double longitude;
  final double heading;
  final DateTime lastUpdated;
}
