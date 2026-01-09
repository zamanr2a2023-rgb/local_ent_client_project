import 'dart:async';
import 'dart:developer';

import '../../audit/domain/entities/audit_log_entry.dart';
import '../../auth/domain/entities/user_account.dart';
import '../../profiles/domain/entities/driver_profile.dart';
import '../../profiles/domain/entities/user_profile.dart';
import '../../tariffs/domain/entities/tariff_config.dart';
import '../../tariffs/domain/entities/tariff_multipliers.dart';
import '../../trips/domain/entities/geo_point.dart';
import '../../trips/domain/entities/trip.dart';
import '../../trips/domain/entities/trip_status.dart';
import '../../fleet/domain/entities/vehicle.dart';
import '../../reservations/domain/entities/reservation.dart';

class MockDataStore {
  MockDataStore({DateTime Function()? nowProvider, DateTime? seedNow})
      : _nowProvider = nowProvider ?? DateTime.now,
        _seedNow = seedNow {
    _seedData();
  }

  final DateTime Function() _nowProvider;
  final DateTime? _seedNow;

  final Map<String, UserProfile> _userProfiles = {};
  final Map<String, DriverProfile> _driverProfiles = {};
  final Map<String, GeoPoint> _driverLocations = {};
  final Map<String, Vehicle> _vehicles = {};
  final Map<String, Trip> _trips = {};
  final Map<String, Reservation> _reservations = {};
  final List<AuditLogEntry> _auditLog = [];
  final Map<String, String> _passwordByEmail = {};
  final Map<String, String> _userIdByEmail = {};

  TariffConfig _tariffConfig = const TariffConfig(
    id: 'default-tariff',
    baseFareCents: 300,
    perKilometerCents: 120,
    perMinuteCents: 35,
    waitingPerMinuteCents: 25,
    penaltyCents: 150,
    minimumFareCents: 450,
    cancellationFeeCents: 250,
    cancellationFeeBeforeArrivalCents: 0,
    cancellationFeeAfterArrivalCents: 250,
    noShowWaitingThresholdMinutes: 5,
    noShowFeeCents: 400,
    currencyCode: 'EUR',
  );

  TariffMultipliers _tariffMultipliers = const TariffMultipliers(
    holidayMultiplier: 1.5,
    timeBandMultiplier: 1.2,
    weekdayMultiplier: 1.0,
  );

  int _tripCounter = 0;
  int _reservationCounter = 0;
  UserProfile? _currentSession;

  final StreamController<UserProfile?> _sessionController =
      StreamController<UserProfile?>.broadcast();
  final StreamController<List<AuditLogEntry>> _auditController =
      StreamController<List<AuditLogEntry>>.broadcast();
  final StreamController<List<DriverProfile>> _driverController =
      StreamController<List<DriverProfile>>.broadcast();
  final Map<String, StreamController<Trip>> _tripControllers = {};
  final Map<String, StreamController<List<Trip>>> _driverInboxControllers = {};
  final StreamController<TariffConfig> _tariffController =
      StreamController<TariffConfig>.broadcast();
  final StreamController<TariffMultipliers> _tariffMultipliersController =
      StreamController<TariffMultipliers>.broadcast();

  UserProfile? get currentSession => _currentSession;

  Stream<UserProfile?> watchSession() async* {
    yield _currentSession;
    yield* _sessionController.stream;
  }

  void setSession(UserProfile? profile) {
    _currentSession = profile;
    _sessionController.add(profile);
  }

  UserProfile? findUserByEmail(String email) {
    final userId = _userIdByEmail[email];
    if (userId == null) {
      return null;
    }
    return _userProfiles[userId];
  }

  String? findPasswordForEmail(String email) {
    return _passwordByEmail[email];
  }

  UserProfile fetchUserProfile(String userId) {
    final profile = _userProfiles[userId];
    if (profile == null) {
      throw StateError('User profile not found for id=$userId');
    }
    return profile;
  }

  List<UserProfile> fetchUserProfiles() {
    return _userProfiles.values.toList(growable: false);
  }

  UserProfile updateUserProfile(UserProfile profile) {
    _userProfiles[profile.id] = profile;
    return profile;
  }

  DriverProfile fetchDriverProfile(String driverId) {
    final profile = _driverProfiles[driverId];
    if (profile == null) {
      throw StateError('Driver profile not found for id=$driverId');
    }
    return profile;
  }

  DriverProfile updateDriverProfile(DriverProfile profile) {
    _driverProfiles[profile.userId] = profile;
    _driverController.add(_driverProfiles.values.toList(growable: false));
    return profile;
  }

  GeoPoint fetchDriverLocation(String driverId) {
    final location = _driverLocations[driverId];
    if (location == null) {
      throw StateError('Driver location not found for id=$driverId');
    }
    return location;
  }

  Stream<List<DriverProfile>> watchDriverProfiles() {
    return _driverController.stream;
  }

  List<DriverProfile> fetchDriverProfiles() {
    return _driverProfiles.values.toList(growable: false);
  }

  Vehicle fetchVehicle(String vehicleId) {
    final vehicle = _vehicles[vehicleId];
    if (vehicle == null) {
      throw StateError('Vehicle not found for id=$vehicleId');
    }
    return vehicle;
  }

  List<Vehicle> fetchVehicles() {
    return _vehicles.values.toList(growable: false);
  }

  DriverProfile assignDriverToVehicle({
    required String driverId,
    required String? vehicleId,
  }) {
    final driver = _driverProfiles[driverId];
    if (driver == null) {
      throw StateError('Driver profile not found for id=$driverId');
    }
    if (vehicleId != null && !_vehicles.containsKey(vehicleId)) {
      throw StateError('Vehicle not found for id=$vehicleId');
    }
    for (final entry in _driverProfiles.entries) {
      final profile = entry.value;
      if (profile.userId != driverId &&
          profile.currentVehicleId == vehicleId &&
          vehicleId != null) {
        _driverProfiles[entry.key] =
            profile.copyWith(currentVehicleId: null);
      }
    }
    final updated = driver.copyWith(currentVehicleId: vehicleId);
    _driverProfiles[driverId] = updated;
    _driverController.add(_driverProfiles.values.toList(growable: false));
    return updated;
  }

  TariffConfig get tariffConfig => _tariffConfig;
  TariffMultipliers get tariffMultipliers => _tariffMultipliers;

  Stream<TariffConfig> watchTariffConfig() {
    return _tariffController.stream;
  }

  Stream<TariffMultipliers> watchTariffMultipliers() {
    return _tariffMultipliersController.stream;
  }

  void updateTariffConfig(TariffConfig config) {
    _tariffConfig = config;
    _tariffController.add(config);
  }

  void updateTariffMultipliers(TariffMultipliers multipliers) {
    _tariffMultipliers = multipliers;
    _tariffMultipliersController.add(multipliers);
  }

  Trip createTrip({
    required String riderId,
    required GeoPoint pickup,
    required GeoPoint dropoff,
  }) {
    final tripId = 'trip-${_tripCounter + 1}';
    _tripCounter += 1;
    final now = _nowProvider();
    final trip = Trip(
      id: tripId,
      riderId: riderId,
      status: TripStatus.requested,
      requestedAt: now,
      updatedAt: now,
      pickup: pickup,
      dropoff: dropoff,
    );
    _trips[tripId] = trip;
    _emitTripUpdate(trip);
    return trip;
  }

  Trip updateTrip(Trip trip) {
    _trips[trip.id] = trip;
    _emitTripUpdate(trip);
    return trip;
  }

  Trip fetchTrip(String tripId) {
    final trip = _trips[tripId];
    if (trip == null) {
      throw StateError('Trip not found for id=$tripId');
    }
    return trip;
  }

  Reservation createReservation({
    required String riderId,
    required DateTime scheduledAt,
    required GeoPoint pickup,
    required GeoPoint dropoff,
    String? notes,
  }) {
    final reservationId = 'reservation-${_reservationCounter + 1}';
    _reservationCounter += 1;
    final reservation = Reservation(
      id: reservationId,
      riderId: riderId,
      scheduledAt: scheduledAt,
      pickup: pickup,
      dropoff: dropoff,
      status: ReservationStatus.scheduled,
      notes: notes,
    );
    _reservations[reservationId] = reservation;
    return reservation;
  }

  Reservation updateReservation(Reservation reservation) {
    _reservations[reservation.id] = reservation;
    return reservation;
  }

  Reservation? updateReservationStatusForTrip(
    String tripId,
    ReservationStatus status,
  ) {
    Reservation? reservation;
    for (final entry in _reservations.values) {
      if (entry.tripId == tripId) {
        reservation = entry;
        break;
      }
    }
    if (reservation == null) {
      return null;
    }
    final updated = reservation.copyWith(status: status);
    _reservations[updated.id] = updated;
    return updated;
  }

  bool hasAvailableDriverAt(DateTime scheduledAt) {
    return _driverProfiles.values.any(
      (profile) => profile.availability == DriverAvailability.online,
    );
  }

  bool hasAvailableVehicleAt(DateTime scheduledAt) {
    if (_vehicles.isEmpty) {
      return false;
    }
    final busyVehicleIds = _driverProfiles.values
        .where(
          (profile) =>
              profile.availability == DriverAvailability.busy &&
              profile.currentVehicleId != null,
        )
        .map((profile) => profile.currentVehicleId!)
        .toSet();
    return _vehicles.keys.any((vehicleId) => !busyVehicleIds.contains(vehicleId));
  }

  List<Reservation> dispatchDueReservations(DateTime now) {
    return _reservations.values
        .where((reservation) {
          if (reservation.status != ReservationStatus.scheduled) {
            return false;
          }
          if (reservation.scheduledAt.isAfter(now)) {
            return false;
          }
          final dispatchStart = DateTime(
            reservation.scheduledAt.year,
            reservation.scheduledAt.month,
            reservation.scheduledAt.day,
            5,
          );
          return !now.isBefore(dispatchStart);
        })
        .toList(growable: false);
  }

  List<Reservation> fetchReservations(String clientId) {
    return _reservations.values
        .where((reservation) => reservation.riderId == clientId)
        .toList(growable: false);
  }

  List<Trip> fetchTrips() {
    return _trips.values.toList(growable: false);
  }

  Stream<Trip> watchTrip(String tripId) {
    final controller = _tripControllers.putIfAbsent(
      tripId,
      () => StreamController<Trip>.broadcast(),
    );
    final existing = _trips[tripId];
    if (existing != null) {
      controller.add(existing);
    }
    return controller.stream;
  }

  Stream<List<Trip>> watchDriverInbox(String driverId) {
    final controller = _driverInboxControllers.putIfAbsent(
      driverId,
      () => StreamController<List<Trip>>.broadcast(),
    );
    controller.add(_buildDriverInbox(driverId));
    return controller.stream;
  }

  List<Trip> fetchDriverInbox(String driverId) {
    return _buildDriverInbox(driverId);
  }

  void appendAuditLog(AuditLogEntry entry) {
    _auditLog.add(entry);
    _auditController.add(List<AuditLogEntry>.unmodifiable(_auditLog));
  }

  Stream<List<AuditLogEntry>> watchAuditLog() {
    _auditController.add(List<AuditLogEntry>.unmodifiable(_auditLog));
    return _auditController.stream;
  }

  void seedDriverAvailability() {
    _driverController.add(_driverProfiles.values.toList(growable: false));
  }

  void _emitTripUpdate(Trip trip) {
    final controller = _tripControllers[trip.id];
    controller?.add(trip);
    if (trip.driverId != null) {
      _driverInboxControllers[trip.driverId!]
          ?.add(_buildDriverInbox(trip.driverId!));
    }
  }

  List<Trip> _buildDriverInbox(String driverId) {
    return _trips.values
        .where(
          (trip) =>
              trip.driverId == driverId && trip.status == TripStatus.assigned,
        )
        .toList(growable: false);
  }

  void _seedData() {
    log('Seeding mock data store.', name: 'MockDataStore');
    const clients = [
      UserProfile(
        id: 'client-1',
        role: UserRole.client,
        displayName: 'Cliente Ana',
        balanceCents: 1200,
        debtLimitCents: -2000,
        email: 'cliente1@local.pt',
      ),
      UserProfile(
        id: 'client-2',
        role: UserRole.client,
        displayName: 'Cliente Bruno',
        balanceCents: -500,
        debtLimitCents: -2000,
        email: 'cliente2@local.pt',
      ),
    ];

    const drivers = [
      UserProfile(
        id: 'driver-1',
        role: UserRole.driver,
        displayName: 'Motorista Carla',
        balanceCents: 0,
        debtLimitCents: -2000,
        email: 'motorista1@local.pt',
      ),
      UserProfile(
        id: 'driver-2',
        role: UserRole.driver,
        displayName: 'Motorista Duarte',
        balanceCents: 0,
        debtLimitCents: -2000,
        email: 'motorista2@local.pt',
      ),
    ];

    const admin = UserProfile(
      id: 'admin-1',
      role: UserRole.admin,
      displayName: 'Admin Sofia',
      balanceCents: 0,
      debtLimitCents: -2000,
      email: 'admin@local.pt',
    );

    for (final profile in [...clients, ...drivers, admin]) {
      _userProfiles[profile.id] = profile;
      final email = profile.email ?? profile.id;
      _userIdByEmail[email] = profile.id;
      _passwordByEmail[email] = 'password123';
    }

    const driverProfiles = [
      DriverProfile(
        userId: 'driver-1',
        availability: DriverAvailability.online,
        currentVehicleId: 'vehicle-1',
      ),
      DriverProfile(
        userId: 'driver-2',
        availability: DriverAvailability.online,
        currentVehicleId: 'vehicle-2',
      ),
    ];

    for (final driverProfile in driverProfiles) {
      _driverProfiles[driverProfile.userId] = driverProfile;
    }

    _driverLocations.addAll({
      'driver-1': const GeoPoint(latitude: 38.7223, longitude: -9.1393),
      'driver-2': const GeoPoint(latitude: 38.7369, longitude: -9.1427),
    });

    _vehicles.addAll({
      'vehicle-1': const Vehicle(
        id: 'vehicle-1',
        licensePlate: 'AA-10-BB',
        make: 'Local Motors',
        model: 'Sedan',
        color: 'Cinza',
        capacity: 4,
      ),
      'vehicle-2': const Vehicle(
        id: 'vehicle-2',
        licensePlate: 'CC-20-DD',
        make: 'Local Motors',
        model: 'SUV',
        color: 'Preto',
        capacity: 6,
      ),
    });

    final now = _seedNow ?? _nowProvider();
    final seededTrips = [
      Trip(
        id: 'trip-1',
        riderId: 'client-1',
        driverId: 'driver-1',
        vehicleId: 'vehicle-1',
        status: TripStatus.finalized,
        requestedAt: now.subtract(const Duration(days: 2, hours: 3)),
        updatedAt: now.subtract(const Duration(days: 2, hours: 2, minutes: 30)),
        pickup: const GeoPoint(latitude: 38.7223, longitude: -9.1393),
        dropoff: const GeoPoint(latitude: 38.7147, longitude: -9.1404),
        estimatedFareCents: 950,
        actualFareCents: 1100,
        waitingMinutes: 3,
        tripDurationSeconds: 1800,
        tripDistanceMeters: 7200,
      ),
      Trip(
        id: 'trip-2',
        riderId: 'client-2',
        driverId: 'driver-2',
        vehicleId: 'vehicle-2',
        status: TripStatus.finalized,
        requestedAt: now.subtract(const Duration(days: 1, hours: 4)),
        updatedAt: now.subtract(const Duration(days: 1, hours: 3, minutes: 20)),
        pickup: const GeoPoint(latitude: 38.7369, longitude: -9.1427),
        dropoff: const GeoPoint(latitude: 38.7304, longitude: -9.1450),
        estimatedFareCents: 780,
        actualFareCents: 860,
        waitingMinutes: 2,
        tripDurationSeconds: 2400,
        tripDistanceMeters: 9400,
      ),
      Trip(
        id: 'trip-3',
        riderId: 'client-1',
        driverId: 'driver-2',
        vehicleId: 'vehicle-2',
        status: TripStatus.finalized,
        requestedAt: now.subtract(const Duration(days: 4, hours: 2)),
        updatedAt: now.subtract(const Duration(days: 4, hours: 1, minutes: 20)),
        pickup: const GeoPoint(latitude: 38.7285, longitude: -9.1502),
        dropoff: const GeoPoint(latitude: 38.7253, longitude: -9.1509),
        estimatedFareCents: 640,
        waitingMinutes: 1,
        tripDurationSeconds: 1900,
        tripDistanceMeters: 6100,
      ),
      Trip(
        id: 'trip-4',
        riderId: 'client-2',
        status: TripStatus.requested,
        requestedAt: now.subtract(const Duration(days: 3, hours: 1)),
        updatedAt: now.subtract(const Duration(days: 3, hours: 1)),
        pickup: const GeoPoint(latitude: 38.7242, longitude: -9.1415),
        dropoff: const GeoPoint(latitude: 38.7321, longitude: -9.1464),
        estimatedFareCents: 520,
        waitingMinutes: 0,
        tripDurationSeconds: 1200,
        tripDistanceMeters: 4200,
      ),
    ];
    for (final trip in seededTrips) {
      _trips[trip.id] = trip;
    }
    _tripCounter = seededTrips.length;

    seedDriverAvailability();
  }
}
