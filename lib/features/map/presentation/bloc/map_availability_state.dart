enum MapAvailabilityStatus { loading, available, unavailable }

class MapAvailabilityState {
  const MapAvailabilityState._({required this.status, this.message});

  const MapAvailabilityState.loading()
      : this._(status: MapAvailabilityStatus.loading);

  const MapAvailabilityState.available()
      : this._(status: MapAvailabilityStatus.available);

  const MapAvailabilityState.unavailable({required String message})
      : this._(status: MapAvailabilityStatus.unavailable, message: message);

  final MapAvailabilityStatus status;
  final String? message;
}
