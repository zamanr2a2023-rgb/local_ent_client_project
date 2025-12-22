class DriverLocation {
  const DriverLocation({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.isOnline,
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final bool isOnline;
}
