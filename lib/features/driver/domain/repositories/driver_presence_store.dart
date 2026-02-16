abstract class DriverPresenceStore {
  Future<void> startSession({
    required String driverId,
    required bool isAvailable,
  });

  Future<void> syncAvailability({
    required String driverId,
    required bool isAvailable,
  });

  Future<void> updateHeartbeat(String driverId);

  Future<void> stopSession(String driverId);
}
