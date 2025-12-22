class MapAvailability {
  const MapAvailability._({required this.isAvailable, this.reason});

  const MapAvailability.available() : this._(isAvailable: true);

  const MapAvailability.unavailable({required String reason})
      : this._(isAvailable: false, reason: reason);

  final bool isAvailable;
  final String? reason;
}
