import '../../domain/entities/map_availability_reason.dart';

enum MapAvailabilityStatus { loading, available, unavailable }

class MapAvailabilityState {
  const MapAvailabilityState._({required this.status, this.reason});

  const MapAvailabilityState.loading()
      : this._(status: MapAvailabilityStatus.loading);

  const MapAvailabilityState.available()
      : this._(status: MapAvailabilityStatus.available);

  const MapAvailabilityState.unavailable({required MapAvailabilityReason reason})
      : this._(status: MapAvailabilityStatus.unavailable, reason: reason);

  final MapAvailabilityStatus status;
  final MapAvailabilityReason? reason;
}
