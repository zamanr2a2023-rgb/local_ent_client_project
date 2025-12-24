import '../../domain/entities/driver.dart';
import '../../domain/entities/driver_live_location.dart';
import 'drivers_failure_reason.dart';

abstract class DriversEvent {
  const DriversEvent();
}

class DriversStarted extends DriversEvent {
  const DriversStarted();
}

class AvailableDriversUpdated extends DriversEvent {
  const AvailableDriversUpdated(this.drivers);

  final List<Driver> drivers;
}

class DriversFailed extends DriversEvent {
  const DriversFailed(this.reason);

  final DriversFailureReason reason;
}

class DriverLocationUpdated extends DriversEvent {
  const DriverLocationUpdated(this.location);

  final DriverLiveLocation location;
}

class DriverSelected extends DriversEvent {
  const DriverSelected(this.driverId);

  final String driverId;
}
