import 'dart:async';
import 'dart:developer';

import '../../domain/entities/driver.dart';
import '../../domain/entities/driver_live_location.dart';

class DriversFakeDataSource {
  DriversFakeDataSource({Duration updateInterval = const Duration(seconds: 10)})
    : _updateInterval = updateInterval {
    _seedDrivers();
    _startLocationUpdates();
  }

  final Duration _updateInterval;
  final StreamController<List<Driver>> _availableDriversController =
      StreamController<List<Driver>>.broadcast();
  final Map<String, StreamController<DriverLiveLocation>>
  _liveLocationControllers = <String, StreamController<DriverLiveLocation>>{};
  final Map<String, DriverLiveLocation> _liveLocations =
      <String, DriverLiveLocation>{};
  final Map<String, int> _updateCounters = <String, int>{};
  final List<Driver> _drivers = <Driver>[];
  Timer? _updateTimer;
  static const List<_FleetVehicle> _fleetVehicles = [
    _FleetVehicle(model: 'Toyota Prius', platePrefix: 'LT-48'),
    _FleetVehicle(model: 'Honda Accord', platePrefix: 'LT-23'),
    _FleetVehicle(model: 'Hyundai Kona', platePrefix: 'LT-90'),
    _FleetVehicle(model: 'Nissan Leaf', platePrefix: 'LT-55'),
  ];

  Stream<List<Driver>> watchAvailableDrivers() {
    scheduleMicrotask(() {
      if (!_availableDriversController.isClosed) {
        _emitAvailableDrivers();
        log(
          'Emitted current available drivers snapshot to new subscriber.',
          name: 'DriversFakeDataSource',
        );
      }
    });
    return _availableDriversController.stream;
  }

  Stream<DriverLiveLocation> watchDriverLiveLocation(String driverId) {
    final controller = _liveLocationControllers.putIfAbsent(
      driverId,
      () => StreamController<DriverLiveLocation>.broadcast(),
    );

    final currentLocation = _liveLocations[driverId];
    if (currentLocation != null) {
      scheduleMicrotask(() {
        if (!controller.isClosed) {
          controller.add(currentLocation);
        }
      });
    }

    return controller.stream;
  }

  Future<void> setDriverAvailability({
    required String driverId,
    required bool isAvailable,
  }) async {
    final index = _drivers.indexWhere((driver) => driver.id == driverId);
    if (index == -1) {
      final newDriver = _createDriverProfile(
        driverId,
        isAvailable: isAvailable,
      );
      _drivers.add(newDriver);
      _liveLocations[driverId] = _seedLocationForDriver(driverId);
      _emitAvailableDrivers();
      log(
        'Created new driver profile for driverId=$driverId.',
        name: 'DriversFakeDataSource',
      );
      return;
    }

    final current = _drivers[index];
    if (current.isAvailable == isAvailable) {
      return;
    }

    _drivers[index] = Driver(
      id: current.id,
      name: current.name,
      vehicleModel: current.vehicleModel,
      vehiclePlate: current.vehiclePlate,
      isAvailable: isAvailable,
    );

    log(
      'Driver availability updated for driverId=$driverId, '
      'isAvailable=$isAvailable.',
      name: 'DriversFakeDataSource',
    );

    _emitAvailableDrivers();
  }

  void _seedDrivers() {
    _drivers.addAll(const [
      Driver(
        id: 'driver-001',
        name: 'Maya Lewis',
        vehicleModel: 'Toyota Prius',
        vehiclePlate: 'LT-4821',
        isAvailable: true,
      ),
      Driver(
        id: 'driver-002',
        name: 'Chris Patel',
        vehicleModel: 'Honda Accord',
        vehiclePlate: 'LT-2390',
        isAvailable: true,
      ),
      Driver(
        id: 'driver-003',
        name: 'Sofia Alvarez',
        vehicleModel: 'Hyundai Kona',
        vehiclePlate: 'LT-9074',
        isAvailable: false,
      ),
      Driver(
        id: 'driver-004',
        name: 'Jordan Kim',
        vehicleModel: 'Nissan Leaf',
        vehiclePlate: 'LT-5512',
        isAvailable: true,
      ),
    ]);

    _liveLocations.addAll({
      'driver-001': DriverLiveLocation(
        driverId: 'driver-001',
        latitude: 37.7793,
        longitude: -122.4192,
        heading: 0,
        lastUpdated: DateTime.fromMillisecondsSinceEpoch(0),
      ),
      'driver-002': DriverLiveLocation(
        driverId: 'driver-002',
        latitude: 37.7689,
        longitude: -122.4312,
        heading: 90,
        lastUpdated: DateTime.fromMillisecondsSinceEpoch(0),
      ),
      'driver-003': DriverLiveLocation(
        driverId: 'driver-003',
        latitude: 37.7884,
        longitude: -122.4076,
        heading: 180,
        lastUpdated: DateTime.fromMillisecondsSinceEpoch(0),
      ),
      'driver-004': DriverLiveLocation(
        driverId: 'driver-004',
        latitude: 37.7652,
        longitude: -122.4031,
        heading: 270,
        lastUpdated: DateTime.fromMillisecondsSinceEpoch(0),
      ),
    });

    _emitAvailableDrivers();
    log('Seeded fake drivers and locations.', name: 'DriversFakeDataSource');
  }

  void _emitAvailableDrivers() {
    final availableDrivers = _drivers
        .where((driver) => driver.isAvailable)
        .toList(growable: false);
    _availableDriversController.add(availableDrivers);
  }

  void _startLocationUpdates() {
    _updateTimer?.cancel();
    _updateTimer = Timer.periodic(_updateInterval, (_) {
      for (final entry in _liveLocations.entries) {
        final updated = _nextLocation(entry.value);
        _liveLocations[entry.key] = updated;
        final controller = _liveLocationControllers[entry.key];
        if (controller != null && !controller.isClosed) {
          controller.add(updated);
        }
      }
      log('Updated driver live locations.', name: 'DriversFakeDataSource');
    });
  }

  DriverLiveLocation _nextLocation(DriverLiveLocation current) {
    final counter = (_updateCounters[current.driverId] ?? 0) + 1;
    _updateCounters[current.driverId] = counter;

    final delta = _movementDelta(current.driverId);
    final phase = counter % 4;

    double latitude = current.latitude;
    double longitude = current.longitude;
    double heading = current.heading;

    switch (phase) {
      case 0:
        latitude += delta;
        heading = 0;
        break;
      case 1:
        longitude += delta;
        heading = 90;
        break;
      case 2:
        latitude -= delta;
        heading = 180;
        break;
      case 3:
        longitude -= delta;
        heading = 270;
        break;
    }

    return DriverLiveLocation(
      driverId: current.driverId,
      latitude: latitude,
      longitude: longitude,
      heading: heading,
      lastUpdated: DateTime.now(),
    );
  }

  double _movementDelta(String driverId) {
    final codeSum = driverId.codeUnits.fold<int>(0, (sum, code) => sum + code);
    final magnitude = ((codeSum % 4) + 1) * 0.00008;
    return codeSum.isEven ? magnitude : -magnitude;
  }

  Driver _createDriverProfile(String driverId, {required bool isAvailable}) {
    final name = _resolveDriverName(driverId);
    final vehicle =
        _fleetVehicles[driverId.hashCode.abs() % _fleetVehicles.length];
    final plateSuffix = (driverId.hashCode.abs() % 9000 + 1000)
        .toString()
        .padLeft(4, '0');
    return Driver(
      id: driverId,
      name: name,
      vehicleModel: vehicle.model,
      vehiclePlate: '${vehicle.platePrefix}$plateSuffix',
      isAvailable: isAvailable,
    );
  }

  String _resolveDriverName(String driverId) {
    if (driverId.contains('@')) {
      final localPart = driverId.split('@').first;
      if (localPart.isNotEmpty) {
        return localPart[0].toUpperCase() + localPart.substring(1);
      }
    }
    return driverId;
  }

  DriverLiveLocation _seedLocationForDriver(String driverId) {
    final baseLatitude = 37.7749;
    final baseLongitude = -122.4194;
    final jitter = (driverId.hashCode.abs() % 80) * 0.0001;
    return DriverLiveLocation(
      driverId: driverId,
      latitude: baseLatitude + jitter,
      longitude: baseLongitude - jitter,
      heading: 0,
      lastUpdated: DateTime.now(),
    );
  }
}

class _FleetVehicle {
  const _FleetVehicle({required this.model, required this.platePrefix});

  final String model;
  final String platePrefix;
}
