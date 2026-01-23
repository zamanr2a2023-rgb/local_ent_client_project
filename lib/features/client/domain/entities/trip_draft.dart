import 'transport_type.dart';

class TripDraft {
  const TripDraft({
    required this.destinationLatitude,
    required this.destinationLongitude,
    required this.destinationAddress,
    this.transportType,
  });

  final double destinationLatitude;
  final double destinationLongitude;
  final String destinationAddress;
  final TransportType? transportType;

  TripDraft copyWith({
    double? destinationLatitude,
    double? destinationLongitude,
    String? destinationAddress,
    TransportType? transportType,
  }) {
    return TripDraft(
      destinationLatitude:
          destinationLatitude ?? this.destinationLatitude,
      destinationLongitude:
          destinationLongitude ?? this.destinationLongitude,
      destinationAddress: destinationAddress ?? this.destinationAddress,
      transportType: transportType ?? this.transportType,
    );
  }
}
