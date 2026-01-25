abstract class DriverHeartbeatStore {
  Future<void> updateLastSeenAt(String driverId);
}
