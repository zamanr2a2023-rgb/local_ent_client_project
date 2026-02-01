class DriverLocation {
  final double latitude;
  final double longitude;
  final DateTime? updatedAt;
  final DateTime? lastUpdatedAt;
  final double? heading;
  final double? speed;

  const DriverLocation({
    required this.latitude,
    required this.longitude,
    this.updatedAt,
    this.lastUpdatedAt,
    this.heading,
    this.speed,
  });
}
