import 'transport_type.dart';

class TripDraft {
  const TripDraft({
    required this.destinationLatitude,
    required this.destinationLongitude,
    required this.destinationAddress,
    this.pickupLatitude,
    this.pickupLongitude,
    this.pickupAddress,
    this.transportType,
  });

  final double destinationLatitude;
  final double destinationLongitude;
  final String destinationAddress;
  final double? pickupLatitude;
  final double? pickupLongitude;
  final String? pickupAddress;
  final TransportType? transportType;

  TripDraft copyWith({
    double? destinationLatitude,
    double? destinationLongitude,
    String? destinationAddress,
    double? pickupLatitude,
    double? pickupLongitude,
    String? pickupAddress,
    TransportType? transportType,
  }) {
    return TripDraft(
      destinationLatitude:
          destinationLatitude ?? this.destinationLatitude,
      destinationLongitude:
          destinationLongitude ?? this.destinationLongitude,
      destinationAddress: destinationAddress ?? this.destinationAddress,
      pickupLatitude: pickupLatitude ?? this.pickupLatitude,
      pickupLongitude: pickupLongitude ?? this.pickupLongitude,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      transportType: transportType ?? this.transportType,
    );
  }
}
