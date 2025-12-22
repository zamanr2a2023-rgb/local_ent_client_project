abstract class DriversEvent {
  const DriversEvent();
}

class DriversStarted extends DriversEvent {
  const DriversStarted();
}

class DriverSelected extends DriversEvent {
  const DriverSelected(this.driverId);

  final String driverId;
}
