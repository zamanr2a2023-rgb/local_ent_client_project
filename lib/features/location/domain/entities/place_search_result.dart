class PlaceSearchResult {
  const PlaceSearchResult({
    required this.id,
    required this.label,
    this.primaryText,
    this.secondaryText,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String label;
  final String? primaryText;
  final String? secondaryText;
  final double latitude;
  final double longitude;
}
