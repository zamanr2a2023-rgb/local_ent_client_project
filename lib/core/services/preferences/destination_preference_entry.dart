class DestinationPreferenceEntry {
  const DestinationPreferenceEntry({
    required this.latitude,
    required this.longitude,
    required this.formattedAddress,
  });

  final double latitude;
  final double longitude;
  final String formattedAddress;
}
