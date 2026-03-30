import 'dart:developer' as developer;
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/realtime_db_service.dart';
import '../../domain/entities/trip_location.dart';
import '../../domain/entities/trip.dart';
import '../../domain/entities/trip_event.dart';
import '../../domain/entities/trip_state.dart';
import '../../domain/repositories/trip_assignment_repository.dart';
import '../../domain/services/trip_state_machine.dart';
import '../mappers/trip_firestore_mapper.dart';
import '../mappers/trip_event_firestore_mapper.dart';

class TripAssignmentRepositoryImpl implements TripAssignmentRepository {
  TripAssignmentRepositoryImpl(
    this._firestoreService,
    this._realtimeDbService,
    this._mapper,
    this._eventMapper,
    this._stateMachine,
  );

  final FirestoreService _firestoreService;
  final RealtimeDbService _realtimeDbService;
  final TripFirestoreMapper _mapper;
  final TripEventFirestoreMapper _eventMapper;
  final TripStateMachine _stateMachine;

  static const _activeReservationStatuses = <String>[
    'scheduled',
    'pending',
    'confirmed',
  ];
  static const _averageSpeedKmh = 35.0;
  static const _minReservationWindowMinutes = 15;
  static const _driverSearchRadiusKm = 12.0;
  static const _driverCandidateFetchLimit = 60;
  static const _driverStatusCollection = 'driverStatus';
  static const _driverLocationPath = 'driverLocations';
  static const _locationStaleThreshold = Duration(minutes: 2);

  @override
  Future<bool> hasAvailableDrivers() async {
    developer.log(
      'Pre-check de disponibilidade do cliente delegado ao backend. '
      'Sem leitura direta de driverStatus para evitar conflitos de permissões.',
      name: 'TripAssignmentRepositoryImpl',
      level: 1000,
    );
    return true;
  }

  @override
  Future<bool> isReservationAssignmentAvailable({
    required String driverId,
    required DateTime scheduledAt,
    required TripLocation pickup,
    required TripLocation destination,
    String? excludeReservationId,
  }) async {
    developer.log(
      'A validar atribuição de reserva para motorista $driverId.',
      name: 'TripAssignmentRepositoryImpl',
    );
    final vehicleId = await _fetchActiveVehicleId(driverId);
    if (vehicleId == null) {
      developer.log(
        'Atribuição de reserva recusada: motorista $driverId sem viatura ativa.',
        name: 'TripAssignmentRepositoryImpl',
        level: 1000,
      );
      return false;
    }
    final window = _buildReservationWindow(
      start: scheduledAt,
      pickup: _TripCoordinates(
        latitude: pickup.latitude,
        longitude: pickup.longitude,
      ),
      destination: _TripCoordinates(
        latitude: destination.latitude,
        longitude: destination.longitude,
      ),
    );
    final isAvailable = await _isVehicleAvailableForWindow(
      driverId: driverId,
      vehicleId: vehicleId,
      window: window,
      excludeReservationId: excludeReservationId,
    );
    developer.log(
      'Validação de reserva concluída para motorista $driverId. '
      'vehicleId=$vehicleId disponível=$isAvailable.',
      name: 'TripAssignmentRepositoryImpl',
      level: 1000,
    );
    return isAvailable;
  }

  @override
  Future<String?> reassignTrip({
    required Trip trip,
    required String declinedDriverId,
    required int maxAttempts,
  }) async {
    developer.log(
      'A iniciar reassignment para a viagem ${trip.id}.',
      name: 'TripAssignmentRepositoryImpl',
    );
    final candidates = await _fetchDriverCandidates(trip, declinedDriverId);
    if (candidates.isEmpty) {
      developer.log(
        'Sem candidatos disponíveis para a viagem ${trip.id}.',
        name: 'TripAssignmentRepositoryImpl',
      );
      return null;
    }

    var attempt = 0;
    final currentTrip = await _firestoreService.getDocument<Trip>(
      path: _tripPath(trip.id),
      fromFirestore: (json) => _mapper.fromJson(json, id: trip.id),
    );
    final currentState = currentTrip?.state ?? trip.state;
    if (!_stateMachine.canTransition(
      currentState,
      TripState.driverAssignedWaitingAcceptance,
    )) {
      developer.log(
        'Transição inválida de $currentState para driverAssignedWaitingAcceptance.',
        name: 'TripAssignmentRepositoryImpl',
      );
      return null;
    }
    for (final candidate in candidates) {
      if (attempt >= maxAttempts) {
        break;
      }
      attempt += 1;
      developer.log(
        'Tentativa $attempt de atribuição para ${candidate.id}.',
        name: 'TripAssignmentRepositoryImpl',
      );
      final driverSummary = await _fetchDriverSummary(candidate.id);
      final vehicleSummary = await _fetchVehicleSummary(candidate.vehicleId);
      await _firestoreService.updateDocument(
        path: _tripPath(trip.id),
        data: {
          'assignedDriverId': candidate.id,
          'vehicleId': candidate.vehicleId,
          if (driverSummary != null) 'driverSummary': driverSummary,
          if (vehicleSummary != null) 'vehicleSummary': vehicleSummary,
          'status': _mapper.stateToValue(
            TripState.driverAssignedWaitingAcceptance,
          ),
          'updatedAt': FieldValue.serverTimestamp(),
          'driverAssignedAt': FieldValue.serverTimestamp(),
          'assignmentAttempts': attempt,
        },
      );
      await _recordEvent(
        tripId: trip.id,
        fromState: currentState,
        toState: TripState.driverAssignedWaitingAcceptance,
      );
      developer.log(
        'Motorista ${candidate.id} atribuído com sucesso.',
        name: 'TripAssignmentRepositoryImpl',
      );
      return candidate.id;
    }

    developer.log(
      'Limite de tentativas atingido para ${trip.id}.',
      name: 'TripAssignmentRepositoryImpl',
    );
    return null;
  }

  Future<List<_DriverCandidate>> _fetchDriverCandidates(
    Trip trip,
    String declinedDriverId,
  ) async {
    final nearbyDrivers = await _fetchNearbyDriverLocations(trip);
    if (nearbyDrivers.isEmpty) {
      developer.log(
        'Nenhuma localização próxima encontrada para a viagem ${trip.id}.',
        name: 'TripAssignmentRepositoryImpl',
      );
      return <_DriverCandidate>[];
    }
    final tripWindow = _buildTripWindow(trip);
    final candidates = <_DriverCandidate>[];
    for (final driver in nearbyDrivers) {
      if (driver.id == declinedDriverId) {
        continue;
      }
      final vehicleId = await _fetchActiveVehicleId(driver.id);
      if (vehicleId == null) {
        developer.log(
          'Motorista ${driver.id} sem viatura ativa.',
          name: 'TripAssignmentRepositoryImpl',
        );
        continue;
      }
      final isAvailable = await _isVehicleAvailableForWindow(
        driverId: driver.id,
        vehicleId: vehicleId,
        window: tripWindow,
      );
      if (!isAvailable) {
        developer.log(
          'Viatura $vehicleId indisponível para ${driver.id}.',
          name: 'TripAssignmentRepositoryImpl',
        );
        continue;
      }
      final distanceKm = _haversineKm(
        trip.pickup.latitude,
        trip.pickup.longitude,
        driver.latitude,
        driver.longitude,
      );
      candidates.add(
        _DriverCandidate(
          id: driver.id,
          vehicleId: vehicleId,
          latitude: driver.latitude,
          longitude: driver.longitude,
          distanceKm: distanceKm,
        ),
      );
    }
    candidates.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return candidates;
  }

  Future<String?> _fetchActiveVehicleId(String driverId) async {
    final assignment = await _firestoreService
        .getDocument<Map<String, dynamic>>(
          path: 'driverVehicleAssignments/$driverId',
          fromFirestore: (json) => json,
        );
    final assignmentVehicleId = assignment?['vehicleId'] as String?;
    if (assignmentVehicleId == null || assignmentVehicleId.isEmpty) {
      developer.log(
        'Sem viatura atribuída para o motorista $driverId.',
        name: 'TripAssignmentRepositoryImpl',
      );
      return null;
    }
    final vehicle = await _firestoreService.getDocument<Map<String, dynamic>>(
      path: 'vehicles/$assignmentVehicleId',
      fromFirestore: (json) => json,
    );
    if (vehicle?['isActive'] == true) {
      return assignmentVehicleId;
    }
    developer.log(
      'Viatura $assignmentVehicleId inativa ou inexistente para $driverId.',
      name: 'TripAssignmentRepositoryImpl',
    );
    return null;
  }

  Future<Map<String, dynamic>?> _fetchDriverSummary(String driverId) async {
    try {
      final profile = await _firestoreService.getDocument<Map<String, dynamic>>(
        path: 'driversPublic/$driverId',
        fromFirestore: (json) => json,
      );
      if (profile == null) {
        return null;
      }
      final name =
          ((profile['displayName'] as String?) ??
                  (profile['initials'] as String?))
              ?.trim();
      final photoUrl = (profile['photoUrl'] as String?)?.trim();
      if ((name == null || name.isEmpty) &&
          (photoUrl == null || photoUrl.isEmpty)) {
        return null;
      }
      return {
        if (name != null && name.isNotEmpty) 'displayName': name,
        if (photoUrl != null && photoUrl.isNotEmpty) 'photoUrl': photoUrl,
      };
    } catch (error) {
      developer.log(
        'Erro ao obter resumo do motorista $driverId: $error',
        name: 'TripAssignmentRepositoryImpl',
      );
      return null;
    }
  }

  Future<Map<String, dynamic>?> _fetchVehicleSummary(String vehicleId) async {
    try {
      final vehicle = await _firestoreService.getDocument<Map<String, dynamic>>(
        path: 'vehicles/$vehicleId',
        fromFirestore: (json) => json,
      );
      if (vehicle == null) {
        return null;
      }
      final plate = (vehicle['plate'] as String?)?.trim();
      if (plate == null || plate.isEmpty) {
        return null;
      }
      return {'plate': plate};
    } catch (error) {
      developer.log(
        'Erro ao obter resumo da viatura $vehicleId: $error',
        name: 'TripAssignmentRepositoryImpl',
      );
      return null;
    }
  }

  Future<bool> _isVehicleAvailableForWindow({
    required String driverId,
    required String vehicleId,
    required _ReservationWindow window,
    String? excludeReservationId,
  }) async {
    final hasActiveTrip = await _hasActiveTrip(vehicleId);
    if (hasActiveTrip) {
      return false;
    }
    final hasOverlap = await _hasOverlappingReservations(
      driverId,
      window,
      excludeReservationId: excludeReservationId,
    );
    return !hasOverlap;
  }

  Future<bool> _hasActiveTrip(String vehicleId) async {
    final activeTrips = await _firestoreService.getCollectionQuery<String>(
      path: 'trips',
      queryBuilder: (collection) => collection
          .where('vehicleId', isEqualTo: vehicleId)
          .where('isActive', isEqualTo: true)
          .limit(1),
      fromFirestore: (json, id) => id,
    );
    if (activeTrips.isNotEmpty) {
      developer.log(
        'Viatura $vehicleId com viagem ativa (isActive=true).',
        name: 'TripAssignmentRepositoryImpl',
      );
      return true;
    }
    return false;
  }

  Future<bool> _hasOverlappingReservations(
    String driverId,
    _ReservationWindow window, {
    String? excludeReservationId,
  }) async {
    final dayBounds = _dayBounds(window.start);
    final reservations = await _firestoreService
        .getCollectionQuery<_ReservationSnapshot>(
          path: 'reservations',
          queryBuilder: (collection) => collection
              .where('assignedDriverId', isEqualTo: driverId)
              .where('status', whereIn: _activeReservationStatuses)
              .where('scheduledAt', isGreaterThanOrEqualTo: dayBounds.start)
              .where('scheduledAt', isLessThan: dayBounds.end),
          fromFirestore: (json, id) => _ReservationSnapshot(
            id: id,
            scheduledAt: _parseTimestamp(json['scheduledAt']),
            pickup: json['pickup'] as Map<String, dynamic>?,
            destination: json['destination'] as Map<String, dynamic>?,
          ),
        );
    for (final reservation in reservations) {
      if (reservation.id == excludeReservationId) {
        continue;
      }
      if (reservation.scheduledAt == null) {
        developer.log(
          'Reserva ${reservation.id} sem horário, bloqueada.',
          name: 'TripAssignmentRepositoryImpl',
        );
        return true;
      }
      final pickup = _parseReservationLocation(reservation.pickup);
      final destination = _parseReservationLocation(reservation.destination);
      if (pickup == null || destination == null) {
        developer.log(
          'Reserva ${reservation.id} sem rota, bloqueada.',
          name: 'TripAssignmentRepositoryImpl',
        );
        return true;
      }
      final reservationWindow = _buildReservationWindow(
        start: reservation.scheduledAt!,
        pickup: pickup,
        destination: destination,
      );
      if (_windowsOverlap(window, reservationWindow)) {
        return true;
      }
    }
    return false;
  }

  Future<List<_DriverLocationSnapshot>> _fetchNearbyDriverLocations(
    Trip trip,
  ) async {
    developer.log(
      'A procurar motoristas perto da viagem ${trip.id} via RTDB.',
      name: 'TripAssignmentRepositoryImpl',
    );
    developer.log(
      'A consultar motoristas disponíveis com filtro isAvailable=true.',
      name: 'TripAssignmentRepositoryImpl',
    );
    final availableDriverIds = await _firestoreService
        .getCollectionQuery<String>(
          path: _driverStatusCollection,
          queryBuilder: (collection) => collection
              .where('isAvailable', isEqualTo: true)
              .limit(_driverCandidateFetchLimit),
          fromFirestore: (json, id) => id,
        );
    if (availableDriverIds.isEmpty) {
      developer.log(
        'Sem motoristas disponíveis para a viagem ${trip.id}.',
        name: 'TripAssignmentRepositoryImpl',
      );
      return <_DriverLocationSnapshot>[];
    }
    developer.log(
      'Motoristas disponíveis encontrados: ${availableDriverIds.length}.',
      name: 'TripAssignmentRepositoryImpl',
    );
    final candidates = <_DriverLocationSnapshot>[];
    final locationSnapshots = await Future.wait(
      availableDriverIds.map((driverId) async {
        final payload = await _realtimeDbService.fetchValue(
          '$_driverLocationPath/$driverId',
        );
        final location = _parseRealtimeLocation(payload);
        if (location == null) {
          developer.log(
            'Sem localização RTDB válida para o condutor $driverId.',
            name: 'TripAssignmentRepositoryImpl',
          );
          return null;
        }
        if (location.updatedAt != null) {
          final now = DateTime.now();
          if (now.difference(location.updatedAt!) > _locationStaleThreshold) {
            developer.log(
              'Localização RTDB desatualizada para o condutor $driverId.',
              name: 'TripAssignmentRepositoryImpl',
            );
            return null;
          }
        }
        final distanceKm = _haversineKm(
          trip.pickup.latitude,
          trip.pickup.longitude,
          location.latitude,
          location.longitude,
        );
        if (distanceKm > _driverSearchRadiusKm) {
          return null;
        }
        return _DriverLocationSnapshot(
          id: driverId,
          latitude: location.latitude,
          longitude: location.longitude,
        );
      }),
    );
    candidates.addAll(
      locationSnapshots.whereType<_DriverLocationSnapshot>(),
    );
    developer.log(
      'Motoristas próximos encontrados: ${candidates.length}.',
      name: 'TripAssignmentRepositoryImpl',
    );
    return candidates;
  }

  _DriverLocation? _parseRealtimeLocation(Map<String, dynamic>? payload) {
    if (payload == null) {
      return null;
    }
    final listCoordinates = payload['l'];
    final latitude = _parseListCoordinate(listCoordinates, index: 0);
    final longitude = _parseListCoordinate(listCoordinates, index: 1);
    if (latitude == null || longitude == null) {
      return null;
    }
    final updatedAt = _parseEpochTimestamp(payload['ts']);
    if (updatedAt == null) {
      return null;
    }
    return _DriverLocation(
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
      updatedAt: updatedAt,
    );
  }

  num? _parseListCoordinate(Object? value, {required int index}) {
    if (value is List && value.length > index && value[index] is num) {
      return value[index] as num;
    }
    return null;
  }

  DateTime? _parseEpochTimestamp(Object? value) {
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }

  _ReservationWindow _buildTripWindow(Trip trip) {
    final start =
        trip.timestamps.requestedAt ??
        trip.timestamps.createdAt ??
        DateTime.now();
    return _buildReservationWindow(
      start: start,
      pickup: _TripCoordinates(
        latitude: trip.pickup.latitude,
        longitude: trip.pickup.longitude,
      ),
      destination: _TripCoordinates(
        latitude: trip.destination.latitude,
        longitude: trip.destination.longitude,
      ),
    );
  }

  _ReservationWindow _buildReservationWindow({
    required DateTime start,
    required _TripCoordinates pickup,
    required _TripCoordinates destination,
  }) {
    final durationMinutes = _estimateDurationMinutes(pickup, destination);
    final end = start.add(Duration(minutes: durationMinutes));
    return _ReservationWindow(start: start, end: end);
  }

  int _estimateDurationMinutes(
    _TripCoordinates pickup,
    _TripCoordinates destination,
  ) {
    final distanceKm = _haversineKm(
      pickup.latitude,
      pickup.longitude,
      destination.latitude,
      destination.longitude,
    );
    final durationMinutes = distanceKm == 0
        ? 0
        : ((distanceKm / _averageSpeedKmh) * 60).ceil();
    return math.max(durationMinutes, _minReservationWindowMinutes);
  }

  _ReservationWindow _dayBounds(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return _ReservationWindow(start: start, end: end);
  }

  bool _windowsOverlap(_ReservationWindow a, _ReservationWindow b) {
    return a.start.isBefore(b.end) && b.start.isBefore(a.end);
  }

  _TripCoordinates? _parseReservationLocation(Map<String, dynamic>? payload) {
    if (payload == null) {
      return null;
    }
    final latitude = payload['latitude'];
    final longitude = payload['longitude'];
    if (latitude is num && longitude is num) {
      return _TripCoordinates(
        latitude: latitude.toDouble(),
        longitude: longitude.toDouble(),
      );
    }
    return null;
  }

  DateTime? _parseTimestamp(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }

  double _haversineKm(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRadians(endLat - startLat);
    final dLng = _toRadians(endLng - startLng);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(startLat)) *
            math.cos(_toRadians(endLat)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  double _toRadians(double degrees) {
    return degrees * (math.pi / 180);
  }

  String _tripPath(String tripId) {
    return 'trips/$tripId';
  }

  Future<void> _recordEvent({
    required String tripId,
    required TripState fromState,
    required TripState toState,
  }) {
    final eventId = _firestoreService.generateDocumentId(
      'tripEvents/$tripId/events',
    );
    return _firestoreService.setDocument<TripEvent>(
      path: _eventPath(tripId, eventId),
      value: TripEvent(
        id: eventId,
        tripId: tripId,
        fromState: fromState,
        toState: toState,
        actorId: 'system',
      ),
      toFirestore: _eventMapper.toCreateJson,
    );
  }

  String _eventPath(String tripId, String eventId) {
    return 'tripEvents/$tripId/events/$eventId';
  }
}

class _DriverCandidate {
  const _DriverCandidate({
    required this.id,
    required this.vehicleId,
    required this.latitude,
    required this.longitude,
    required this.distanceKm,
  });

  final String id;
  final String vehicleId;
  final double latitude;
  final double longitude;
  final double distanceKm;
}

class _ReservationWindow {
  const _ReservationWindow({required this.start, required this.end});

  final DateTime start;
  final DateTime end;
}

class _TripCoordinates {
  const _TripCoordinates({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;
}

class _ReservationSnapshot {
  const _ReservationSnapshot({
    required this.id,
    required this.scheduledAt,
    required this.pickup,
    required this.destination,
  });

  final String id;
  final DateTime? scheduledAt;
  final Map<String, dynamic>? pickup;
  final Map<String, dynamic>? destination;
}

class _DriverLocationSnapshot {
  const _DriverLocationSnapshot({
    required this.id,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final double latitude;
  final double longitude;
}

class _DriverLocation {
  const _DriverLocation({
    required this.latitude,
    required this.longitude,
    required this.updatedAt,
  });

  final double latitude;
  final double longitude;
  final DateTime? updatedAt;
}
