class DriverLocation {
  final double latitude;
  final double longitude;
  final DateTime? updatedAt;
  final double? heading;
  final double? speed;

  const DriverLocation({
    required this.latitude,
    required this.longitude,
    this.updatedAt,
    this.heading,
    this.speed,
  });
}
