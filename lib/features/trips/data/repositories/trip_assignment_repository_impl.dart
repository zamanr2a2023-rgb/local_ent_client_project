import 'dart:developer' as developer;
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/realtime_db_service.dart';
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
    if (!_stateMachine.canTransition(currentState, TripState.driverAssigned)) {
      developer.log(
        'Transição inválida de $currentState para driverAssigned.',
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
      await _firestoreService.updateDocument(
        path: _tripPath(trip.id),
        data: {
          'assignedDriverId': candidate.id,
          'status': _mapper.stateToValue(TripState.driverAssigned),
          'updatedAt': FieldValue.serverTimestamp(),
          'driverAssignedAt': FieldValue.serverTimestamp(),
          'assignmentAttempts': attempt,
        },
      );
      await _recordEvent(
        tripId: trip.id,
        fromState: currentState,
        toState: TripState.driverAssigned,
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
    final availableDrivers = await _fetchAvailableDriverIds();
    if (availableDrivers.isEmpty) {
      return <_DriverCandidate>[];
    }
    final candidates = <_DriverCandidate>[];
    for (final driverId in availableDrivers) {
      if (driverId == declinedDriverId) {
        continue;
      }
      final location = await _fetchDriverLocation(driverId);
      if (location == null) {
        continue;
      }
      final distanceKm = _haversineKm(
        trip.pickup.latitude,
        trip.pickup.longitude,
        location.latitude,
        location.longitude,
      );
      candidates.add(
        _DriverCandidate(
          id: driverId,
          latitude: location.latitude,
          longitude: location.longitude,
          distanceKm: distanceKm,
        ),
      );
    }
    candidates.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return candidates;
  }

  Future<List<String>> _fetchAvailableDriverIds() async {
    final drivers = await _firestoreService.getCollectionQuery<_DriverSnapshot>(
      path: 'users',
      queryBuilder: (collection) => collection
          .where('role', isEqualTo: 'driver')
          .where('isActive', isEqualTo: true),
      fromFirestore: (json, id) => _DriverSnapshot(
        id: id,
        availability: json['availability'] as bool?,
      ),
    );
    final available = <String>[];
    for (final driver in drivers) {
      if (driver.availability == false) {
        continue;
      }
      final status = await _firestoreService.getDocument<Map<String, dynamic>>(
        path: 'drivers/${driver.id}/status',
        fromFirestore: (json) => json,
      );
      final isAvailable = status?['isAvailable'] as bool?;
      if (isAvailable == false) {
        continue;
      }
      available.add(driver.id);
    }
    developer.log(
      'Motoristas disponíveis encontrados: ${available.length}.',
      name: 'TripAssignmentRepositoryImpl',
    );
    return available;
  }

  Future<_DriverLocation?> _fetchDriverLocation(String driverId) async {
    final realtimePath = 'driverLocations/$driverId';
    final realtimeData = await _realtimeDbService.fetchValue(realtimePath);
    final realtimeLocation = _parseLocation(realtimeData);
    if (realtimeLocation != null) {
      return realtimeLocation;
    }
    final firestoreData = await _firestoreService.getDocument(
      path: realtimePath,
      fromFirestore: (json) => json,
    );
    return _parseLocation(firestoreData);
  }

  _DriverLocation? _parseLocation(Map<String, dynamic>? payload) {
    if (payload == null) {
      return null;
    }
    final latitude = payload['latitude'] ?? payload['lat'];
    final longitude = payload['longitude'] ?? payload['lng'];
    if (latitude is num && longitude is num) {
      return _DriverLocation(
        latitude: latitude.toDouble(),
        longitude: longitude.toDouble(),
      );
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
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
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
    final eventId =
        _firestoreService.generateDocumentId('tripEvents/$tripId/events');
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

class _DriverSnapshot {
  const _DriverSnapshot({
    required this.id,
    required this.availability,
  });

  final String id;
  final bool? availability;
}

class _DriverCandidate {
  const _DriverCandidate({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.distanceKm,
  });

  final String id;
  final double latitude;
  final double longitude;
  final double distanceKm;
}

class _DriverLocation {
  const _DriverLocation({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;
}
