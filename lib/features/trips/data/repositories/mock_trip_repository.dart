import 'dart:developer';
import 'dart:math' as math;

import '../../domain/entities/driver_response.dart';
import '../../domain/entities/geo_point.dart';
import '../../domain/entities/extension_request_status.dart';
import '../../domain/entities/trip.dart';
import '../../domain/entities/trip_status.dart';
import '../../domain/repositories/trips_repository.dart';
import '../../domain/rules/trip_state_machine.dart';
import '../../../profiles/domain/entities/driver_profile.dart';
import '../../../reservations/domain/entities/reservation.dart';
import '../../../shared/data/mock_data_store.dart';
import '../../../../core/time/clock.dart';
import '../services/mock_trip_metrics_service.dart';
import '../../../billing/domain/repositories/pricing_repository.dart';
import '../../../billing/domain/repositories/balance_repository.dart';
import '../../../tariffs/domain/repositories/tariff_repository.dart';
import '../../../billing/domain/use_cases/compute_fare.dart';
import '../../../billing/domain/use_cases/apply_charge.dart';
import '../../../billing/domain/rules/tariff_multiplier_selector.dart';

class MockTripRepository implements TripsRepository {
  MockTripRepository(
    this._store,
    this._clock,
    this._tariffRepository,
    this._pricingRepository,
    this._balanceRepository,
  )   : _metricsService = MockTripMetricsService(_clock),
        _multiplierSelector = const TariffMultiplierSelector();

  final MockDataStore _store;
  final Clock _clock;
  final TariffRepository _tariffRepository;
  final PricingRepository _pricingRepository;
  final BalanceRepository _balanceRepository;
  final MockTripMetricsService _metricsService;
  final TariffMultiplierSelector _multiplierSelector;
  final TripStateMachine _stateMachine = const TripStateMachine();

  @override
  Future<Trip> createImmediateTripRequest({
    required String clientId,
    required GeoPoint pickup,
    required GeoPoint destination,
  }) async {
    log(
      'Creating mock trip for clientId=$clientId.',
      name: 'MockTripRepository',
    );
    final trip = _store.createTrip(
      riderId: clientId,
      pickup: pickup,
      dropoff: destination,
    );
    log(
      'Mock trip created with tripId=${trip.id}.',
      name: 'MockTripRepository',
    );
    return trip;
  }

  @override
  Future<Trip> fetchTrip({required String tripId}) async {
    log('Fetching trip tripId=$tripId.', name: 'MockTripRepository');
    return _store.fetchTrip(tripId);
  }

  @override
  Future<Trip> assignDriver({
    required String tripId,
  }) async {
    log('Assigning driver for tripId=$tripId.', name: 'MockTripRepository');
    final trip = _store.fetchTrip(tripId);
    if (trip.status != TripStatus.requested) {
      log(
        'Trip $tripId not in requested state, status=${trip.status.name}.',
        name: 'MockTripRepository',
      );
      return trip;
    }

    final driver = _selectClosestAvailableDriver(trip.pickup);
    if (driver == null) {
      log(
        'No available drivers for tripId=$tripId.',
        name: 'MockTripRepository',
      );
      throw StateError('No drivers available.');
    }

    final updatedTrip = _stateMachine.transition(
      trip: trip.copyWith(
        driverId: driver.userId,
        vehicleId: driver.currentVehicleId,
      ),
      nextStatus: TripStatus.assigned,
      timestamp: _clock.now(),
    );
    _store.updateTrip(updatedTrip);

    _store.updateDriverProfile(
      driver.copyWith(
        availability: DriverAvailability.busy,
        activeTripId: updatedTrip.id,
      ),
    );

    log(
      'Driver ${driver.userId} assigned to tripId=$tripId.',
      name: 'MockTripRepository',
    );
    return updatedTrip;
  }

  @override
  Future<Trip> driverRespond({
    required String tripId,
    required DriverResponse response,
  }) async {
    log(
      'Driver response for tripId=$tripId, response=${response.name}.',
      name: 'MockTripRepository',
    );
    final trip = _store.fetchTrip(tripId);
    if (trip.driverId == null) {
      throw StateError('Trip has no assigned driver.');
    }

    final nextStatus = response == DriverResponse.accept
        ? TripStatus.accepted
        : TripStatus.declined;

    final updatedTrip = _stateMachine.transition(
      trip: trip,
      nextStatus: nextStatus,
      timestamp: _clock.now(),
    );
    _store.updateTrip(updatedTrip);
    if (response == DriverResponse.decline) {
      _store.updateReservationStatusForTrip(
        updatedTrip.id,
        ReservationStatus.failed,
      );
    }

    if (response == DriverResponse.decline) {
      final driverProfile = _store.fetchDriverProfile(trip.driverId!);
      _store.updateDriverProfile(
        driverProfile.copyWith(
          availability: DriverAvailability.online,
          activeTripId: null,
        ),
      );
    }

    log(
      'Driver response processed for tripId=$tripId, status=${updatedTrip.status.name}.',
      name: 'MockTripRepository',
    );
    return updatedTrip;
  }

  @override
  Future<Trip> updateTripStatus({
    required String tripId,
    required TripStatus nextStatus,
  }) async {
    log(
      'Updating trip status for tripId=$tripId to ${nextStatus.name}.',
      name: 'MockTripRepository',
    );
    final trip = _store.fetchTrip(tripId);
    if (nextStatus == TripStatus.finalized) {
      return _finalizeTrip(trip);
    }
    final syncedTrip = _syncExtensionWindow(trip);
    final multiplierTrip = await _applyFareMultiplier(syncedTrip, nextStatus);
    final metricsTrip = _metricsService.applyMetrics(
      trip: multiplierTrip,
      nextStatus: nextStatus,
    );
    final updatedTrip = _stateMachine.transition(
      trip: metricsTrip,
      nextStatus: nextStatus,
      timestamp: _clock.now(),
    );
    _store.updateTrip(updatedTrip);

    if (nextStatus == TripStatus.finalized ||
        nextStatus == TripStatus.charged ||
        nextStatus == TripStatus.declined) {
      _releaseDriver(updatedTrip);
    }

    return updatedTrip;
  }

  Future<Trip> _applyFareMultiplier(Trip trip, TripStatus nextStatus) async {
    if (nextStatus != TripStatus.inTrip || trip.fareMultiplier != null) {
      return trip;
    }
    final multipliers = await _tariffRepository.fetchTariffMultipliers();
    final selection = _multiplierSelector.select(_clock.now(), multipliers);
    log(
      'Applying fare multiplier type=${selection.type.name} '
      'value=${selection.multiplier} for tripId=${trip.id}.',
      name: 'MockTripRepository',
    );
    return trip.copyWith(fareMultiplier: selection.multiplier);
  }

  Trip _syncExtensionWindow(Trip trip) {
    if (trip.status != TripStatus.extensionWindow ||
        trip.extensionWindowEndsAt == null ||
        trip.extensionUsed) {
      return trip;
    }
    final now = _clock.now();
    if (now.isAfter(trip.extensionWindowEndsAt!)) {
      final expiredTrip = trip.copyWith(
        extensionStatus: ExtensionRequestStatus.expired,
        extensionUsed: true,
      );
      _store.updateTrip(expiredTrip);
      return expiredTrip;
    }
    return trip;
  }

  @override
  Future<Trip> cancelTrip({
    required String tripId,
    required TripStatus status,
    int? cancellationFeeCents,
    String? cancellationReason,
    String? cancellationNote,
  }) async {
    log(
      'Cancelling tripId=$tripId with status=${status.name}.',
      name: 'MockTripRepository',
    );
    final trip = _store.fetchTrip(tripId);
    final updatedTrip = _stateMachine.transition(
      trip: trip.copyWith(
        actualFareCents: cancellationFeeCents ?? trip.actualFareCents,
        cancellationReason: cancellationReason,
        cancellationNote: cancellationNote,
      ),
      nextStatus: status,
      timestamp: _clock.now(),
    );
    _store.updateTrip(updatedTrip);
    _releaseDriver(updatedTrip);
    _store.updateReservationStatusForTrip(
      updatedTrip.id,
      ReservationStatus.failed,
    );
    return updatedTrip;
  }

  @override
  Future<Trip> markNoShow({
    required String tripId,
    required int feeCents,
  }) async {
    log('Marking no-show for tripId=$tripId.', name: 'MockTripRepository');
    final trip = _store.fetchTrip(tripId);
    final updatedTrip = _stateMachine.transition(
      trip: trip.copyWith(actualFareCents: feeCents),
      nextStatus: TripStatus.noShow,
      timestamp: _clock.now(),
    );
    _store.updateTrip(updatedTrip);
    _releaseDriver(updatedTrip);
    _store.updateReservationStatusForTrip(
      updatedTrip.id,
      ReservationStatus.failed,
    );
    return updatedTrip;
  }

  Future<Trip> _finalizeTrip(Trip trip) async {
    if (trip.actualFareCents != null || trip.status == TripStatus.charged) {
      return trip;
    }
    final now = _clock.now();
    final extensionMinutes = _computeExtensionMinutes(trip, now);
    final tariffConfig = await _tariffRepository.fetchTariffConfig();
    final fareCents = await ComputeFareUseCase(_pricingRepository).execute(
      ComputeFareRequest(
        trip: trip.copyWith(extensionWaitingMinutes: extensionMinutes),
        tariffConfig: tariffConfig,
      ),
    );
    await ApplyChargeUseCase(_balanceRepository).execute(
      ApplyChargeRequest(tripId: trip.id, amountCents: fareCents),
    );
    final finalized = _stateMachine.transition(
      trip: trip.copyWith(
        actualFareCents: fareCents,
        extensionWaitingMinutes: extensionMinutes,
      ),
      nextStatus: TripStatus.finalized,
      timestamp: now,
    );
    final charged = _stateMachine.transition(
      trip: finalized,
      nextStatus: TripStatus.charged,
      timestamp: now,
    );
    _store.updateTrip(charged);
    _store.updateReservationStatusForTrip(
      charged.id,
      ReservationStatus.completed,
    );
    return charged;
  }

  int _computeExtensionMinutes(Trip trip, DateTime now) {
    final acceptedAt = trip.extensionAcceptedAt;
    if (acceptedAt == null) {
      return 0;
    }
    final elapsed = now.difference(acceptedAt);
    return elapsed.isNegative ? 0 : elapsed.inMinutes;
  }

  @override
  Future<Trip> requestExtension({required String tripId}) async {
    log('Extension requested for tripId=$tripId.', name: 'MockTripRepository');
    final trip = _syncExtensionWindow(_store.fetchTrip(tripId));
    if (!_canRequestExtension(trip)) {
      throw StateError('Extension request not allowed.');
    }
    final updated = trip.copyWith(
      extensionStatus: ExtensionRequestStatus.requested,
      extensionRequestedAt: _clock.now(),
    );
    _store.updateTrip(updated);
    return updated;
  }

  @override
  Future<Trip> respondToExtension({
    required String tripId,
    required bool accepted,
  }) async {
    log(
      'Extension response for tripId=$tripId accepted=$accepted.',
      name: 'MockTripRepository',
    );
    final trip = _syncExtensionWindow(_store.fetchTrip(tripId));
    if (trip.extensionStatus != ExtensionRequestStatus.requested ||
        trip.extensionUsed) {
      throw StateError('No pending extension request.');
    }
    if (!accepted) {
      final declined = trip.copyWith(
        extensionStatus: ExtensionRequestStatus.declined,
        extensionUsed: true,
      );
      _store.updateTrip(declined);
      return _finalizeTrip(declined);
    }
    final acceptedTrip = trip.copyWith(
      extensionStatus: ExtensionRequestStatus.accepted,
      extensionAcceptedAt: _clock.now(),
      extensionUsed: true,
    );
    _store.updateTrip(acceptedTrip);
    return acceptedTrip;
  }

  bool _canRequestExtension(Trip trip) {
    final endsAt = trip.extensionWindowEndsAt;
    if (trip.status != TripStatus.extensionWindow ||
        endsAt == null ||
        trip.extensionUsed) {
      return false;
    }
    final now = _clock.now();
    return now.isBefore(endsAt) &&
        trip.extensionStatus == ExtensionRequestStatus.none;
  }

  @override
  Future<List<Trip>> fetchTrips() async {
    log('Fetching all trips.', name: 'MockTripRepository');
    return _store.fetchTrips();
  }

  @override
  Stream<Trip> watchTrip({
    required String tripId,
  }) {
    log('Trip stream requested for tripId=$tripId.',
        name: 'MockTripRepository');
    return _store.watchTrip(tripId);
  }

  @override
  Stream<List<Trip>> watchDriverInbox({
    required String driverId,
  }) {
    log(
      'Driver inbox stream requested for driverId=$driverId.',
      name: 'MockTripRepository',
    );
    return _store.watchDriverInbox(driverId);
  }

  DriverProfile? _selectClosestAvailableDriver(GeoPoint pickup) {
    DriverProfile? selectedDriver;
    double? smallestDistance;
    final drivers = _store.fetchDriverProfiles();
    log(
      'Selecting driver from ${drivers.length} candidates.',
      name: 'MockTripRepository',
    );

    for (final profile in drivers) {
      if (profile.availability != DriverAvailability.online) {
        continue;
      }
      final location = _store.fetchDriverLocation(profile.userId);
      final distance = _distanceBetween(pickup, location);
      if (smallestDistance == null || distance < smallestDistance) {
        smallestDistance = distance;
        selectedDriver = profile;
        continue;
      }
      if (distance == smallestDistance &&
          selectedDriver != null &&
          profile.userId.compareTo(selectedDriver.userId) < 0) {
        selectedDriver = profile;
      }
    }

    return selectedDriver;
  }

  void _releaseDriver(Trip trip) {
    final driverId = trip.driverId;
    if (driverId == null) {
      return;
    }
    final driverProfile = _store.fetchDriverProfile(driverId);
    _store.updateDriverProfile(
      driverProfile.copyWith(
        availability: DriverAvailability.online,
        activeTripId: null,
      ),
    );
  }

  double _distanceBetween(GeoPoint start, GeoPoint end) {
    final latDelta = start.latitude - end.latitude;
    final lngDelta = start.longitude - end.longitude;
    return math.sqrt(latDelta * latDelta + lngDelta * lngDelta);
  }
}
