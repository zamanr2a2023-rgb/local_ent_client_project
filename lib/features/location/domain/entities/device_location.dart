class DeviceLocation {
  const DeviceLocation({
    required this.latitude,
    required this.longitude,
    required this.heading,
    required this.accuracy,
    required this.speed,
    required this.timestamp,
  });

  final double latitude;
  final double longitude;
  final double heading;
  final double accuracy;
  final double speed;
  final DateTime timestamp;
}
