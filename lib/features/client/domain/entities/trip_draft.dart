class TripDraft {
  const TripDraft({
    required this.destinationLatitude,
    required this.destinationLongitude,
    required this.destinationAddress,
  });

  final double destinationLatitude;
  final double destinationLongitude;
  final String destinationAddress;

  TripDraft copyWith({
    double? destinationLatitude,
    double? destinationLongitude,
    String? destinationAddress,
  }) {
    return TripDraft(
      destinationLatitude:
          destinationLatitude ?? this.destinationLatitude,
      destinationLongitude:
          destinationLongitude ?? this.destinationLongitude,
      destinationAddress: destinationAddress ?? this.destinationAddress,
    );
  }
}
