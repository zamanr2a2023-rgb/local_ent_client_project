import 'map_availability_reason.dart';

class MapAvailability {
  const MapAvailability._({required this.isAvailable, this.reason});

  const MapAvailability.available() : this._(isAvailable: true);

  const MapAvailability.unavailable({required MapAvailabilityReason reason})
      : this._(isAvailable: false, reason: reason);

  final bool isAvailable;
  final MapAvailabilityReason? reason;
}
