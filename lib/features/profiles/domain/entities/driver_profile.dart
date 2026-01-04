enum DriverAvailability { offline, online, busy }

class DriverProfile {
  const DriverProfile({
    required this.userId,
    required this.availability,
    this.currentVehicleId,
    this.activeTripId,
  });

  final String userId;
  final DriverAvailability availability;
  final String? currentVehicleId;
  final String? activeTripId;

  DriverProfile copyWith({
    DriverAvailability? availability,
    String? currentVehicleId,
    String? activeTripId,
  }) {
    return DriverProfile(
      userId: userId,
      availability: availability ?? this.availability,
      currentVehicleId: currentVehicleId ?? this.currentVehicleId,
      activeTripId: activeTripId ?? this.activeTripId,
    );
  }
}
