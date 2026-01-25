import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/network/queued_write_executor.dart';
import '../../domain/entities/client_trip_filter.dart';
import '../../domain/entities/client_trip_status.dart';
import '../../domain/entities/trip.dart';
import '../../domain/entities/trip_date_range.dart';
import '../../domain/entities/trip_metering_snapshot.dart';
import '../../domain/entities/trip_state.dart';
import '../../domain/entities/trip_extension_status.dart';
import '../../domain/entities/trip_cancellation_actor.dart';
import '../../domain/entities/trip_cancellation_type.dart';
import '../../domain/repositories/trip_repository.dart';
import '../mappers/trip_firestore_mapper.dart';

class TripRepositoryImpl implements TripRepository {
  TripRepositoryImpl(
    this._firestoreService,
    this._mapper,
    this._writeExecutor,
  );

  final FirestoreService _firestoreService;
  final TripFirestoreMapper _mapper;
  final QueuedWriteExecutor _writeExecutor;

  @override
  Future<Trip?> fetchTrip(String tripId) {
    final path = _tripPath(tripId);
    developer.log(
      'A obter viagem em $path.',
      name: 'TripRepositoryImpl',
    );
    return _firestoreService.getDocument(
      path: path,
      fromFirestore: (json) => _mapper.fromJson(json, id: tripId),
    );
  }

  @override
  Future<void> createTrip(Trip trip) {
    final path = _tripPath(trip.id);
    developer.log(
      'A criar viagem em $path.',
      name: 'TripRepositoryImpl',
    );
    return _writeExecutor.execute(
      description: 'Criar viagem $path',
      action: () => _firestoreService.setDocument(
        path: path,
        value: trip,
        toFirestore: _mapper.toCreateJson,
      ),
    );
  }

  @override
  Stream<Trip?> watchAssignedTripForDriver(String driverId) {
    developer.log(
      'A observar pedido atribuído ao motorista $driverId.',
      name: 'TripRepositoryImpl',
    );
    return _firestoreService
        .streamCollection<Trip>(
          path: 'trips',
          queryBuilder: (collection) => collection
              .where('assignedDriverId', isEqualTo: driverId)
              .where('status', isEqualTo: 'DRIVER_ASSIGNED')
              .limit(1),
          fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
        )
        .map((trips) => trips.isEmpty ? null : trips.first);
  }

  @override
  Stream<Trip?> watchActiveTripForDriver(String driverId) {
    developer.log(
      'A observar viagem ativa do motorista $driverId.',
      name: 'TripRepositoryImpl',
    );
    return _firestoreService
        .streamCollection<Trip>(
          path: 'trips',
          queryBuilder: (collection) => collection
              .where('assignedDriverId', isEqualTo: driverId)
              .where(
                'status',
                whereIn: const [
                  'DRIVER_ACCEPTED',
                  'DRIVER_EN_ROUTE',
                  'DRIVER_ARRIVED',
                  'IN_TRIP',
                  'ARRIVED_DESTINATION',
                  'EXTENSION_WINDOW',
                ],
              )
              .limit(1),
          fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
        )
        .map((trips) => trips.isEmpty ? null : trips.first);
  }

  @override
  Future<void> updateTripStatus({
    required String tripId,
    required TripState state,
    String? reason,
    String? assignedDriverId,
    int? assignmentAttempt,
  }) {
    final path = _tripPath(tripId);
    developer.log(
      'A atualizar estado da viagem em $path para $state.',
      name: 'TripRepositoryImpl',
    );
    return _firestoreService.updateDocument(
      path: path,
      data: {
        'status': _mapper.stateToValue(state),
        if (reason != null) 'driverDeclineReason': reason,
        if (assignedDriverId != null) 'assignedDriverId': assignedDriverId,
        if (assignmentAttempt != null) 'assignmentAttempts': assignmentAttempt,
        'updatedAt': FieldValue.serverTimestamp(),
        if (state == TripState.driverAssigned)
          'driverAssignedAt': FieldValue.serverTimestamp(),
        if (state == TripState.driverAccepted)
          'driverAcceptedAt': FieldValue.serverTimestamp(),
        if (state == TripState.driverEnRoute)
          'driverEnRouteAt': FieldValue.serverTimestamp(),
        if (state == TripState.driverArrived)
          'driverArrivedAt': FieldValue.serverTimestamp(),
        if (state == TripState.inTrip)
          'inTripAt': FieldValue.serverTimestamp(),
        if (state == TripState.arrivedDestination)
          'arrivedDestinationAt': FieldValue.serverTimestamp(),
        if (state == TripState.extensionWindow)
          'extensionWindowAt': FieldValue.serverTimestamp(),
        if (state == TripState.completed)
          'completedAt': FieldValue.serverTimestamp(),
        if (state == TripState.chargeApplied)
          'chargeAppliedAt': FieldValue.serverTimestamp(),
        if (state == TripState.driverDeclined)
          'driverDeclinedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  @override
  Future<void> cancelTrip({
    required String tripId,
    required TripCancellationActor actor,
    required TripCancellationType type,
    required int feeCents,
    String? reason,
  }) {
    final path = _tripPath(tripId);
    developer.log(
      'A cancelar viagem em $path por $actor.',
      name: 'TripRepositoryImpl',
    );
    return _firestoreService.updateDocument(
      path: path,
      data: {
        'status': 'CANCELLED',
        'cancelledAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'cancellation': {
          'actor': _mapper.cancellationActorToValue(actor),
          'type': _mapper.cancellationTypeToValue(type),
          'feeCents': feeCents,
          if (reason != null && reason.isNotEmpty) 'reason': reason,
        },
      },
    );
  }

  @override
  Future<void> updateTripMeteringSnapshot({
    required String tripId,
    required TripMeteringSnapshot snapshot,
  }) {
    final path = _tripPath(tripId);
    developer.log(
      'A atualizar metering da viagem em $path.',
      name: 'TripRepositoryImpl',
    );
    return _firestoreService.updateDocument(
      path: path,
      data: {
        'meteringSnapshot': _mapper.toMeteringSnapshotJson(snapshot),
        'updatedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  @override
  Future<void> requestTripExtension({required String tripId}) {
    final path = _tripPath(tripId);
    developer.log(
      'A pedir extensão para a viagem $tripId.',
      name: 'TripRepositoryImpl',
    );
    return _firestoreService.updateDocument(
      path: path,
      data: {
        'extensionRequestStatus':
            _mapper.extensionStatusToValue(TripExtensionStatus.requested),
        'extensionRequestedAt': FieldValue.serverTimestamp(),
        'extensionRespondedAt': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  @override
  Future<void> respondTripExtension({
    required String tripId,
    required bool isAccepted,
  }) {
    final path = _tripPath(tripId);
    final status = isAccepted
        ? TripExtensionStatus.accepted
        : TripExtensionStatus.declined;
    developer.log(
      'A responder ao pedido de extensão em $tripId com $status.',
      name: 'TripRepositoryImpl',
    );
    return _firestoreService.updateDocument(
      path: path,
      data: {
        'extensionRequestStatus': _mapper.extensionStatusToValue(status),
        'extensionRespondedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  @override
  Future<List<Trip>> fetchTripsForClient({
    required String clientId,
    ClientTripFilter? filter,
  }) {
    developer.log(
      'A obter viagens do cliente $clientId.',
      name: 'TripRepositoryImpl',
    );
    return _firestoreService.getCollectionQuery(
      path: 'trips',
      queryBuilder: (collection) {
        Query<Map<String, dynamic>> query = collection
            .where('clientId', isEqualTo: clientId)
            .orderBy('createdAt', descending: true);
        final statuses = _statusFilter(filter?.status);
        if (statuses != null && statuses.isNotEmpty) {
          query = query.where('status', whereIn: statuses);
        }
        final range = filter?.dateRange;
        if (range?.start != null) {
          query = query.where(
            'createdAt',
            isGreaterThanOrEqualTo: range!.start,
          );
        }
        if (range?.end != null) {
          query = query.where(
            'createdAt',
            isLessThanOrEqualTo: range!.end,
          );
        }
        return query;
      },
      fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
    );
  }

  @override
  Future<List<Trip>> fetchTripsForDriver({
    required String driverId,
    TripDateRange? dateRange,
  }) {
    developer.log(
      'A obter viagens atribuídas ao motorista $driverId.',
      name: 'TripRepositoryImpl',
    );
    return _firestoreService.getCollectionQuery(
      path: 'trips',
      queryBuilder: (collection) {
        Query<Map<String, dynamic>> query = collection
            .where('assignedDriverId', isEqualTo: driverId)
            .orderBy('createdAt', descending: true);
        if (dateRange?.start != null) {
          query = query.where(
            'createdAt',
            isGreaterThanOrEqualTo: dateRange!.start,
          );
        }
        if (dateRange?.end != null) {
          query = query.where(
            'createdAt',
            isLessThanOrEqualTo: dateRange!.end,
          );
        }
        return query;
      },
      fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
    );
  }

  List<String>? _statusFilter(ClientTripStatus? status) {
    if (status == null) {
      return null;
    }
    final states = <TripState>[];
    switch (status) {
      case ClientTripStatus.upcoming:
        states.addAll([
          TripState.requested,
          TripState.driverAssigned,
          TripState.driverAccepted,
          TripState.driverDeclined,
          TripState.driverEnRoute,
          TripState.driverArrived,
        ]);
        break;
      case ClientTripStatus.current:
        states.addAll([
          TripState.inTrip,
          TripState.arrivedDestination,
          TripState.extensionWindow,
        ]);
        break;
      case ClientTripStatus.completed:
        states.addAll([
          TripState.completed,
          TripState.chargeApplied,
        ]);
        break;
    }
    return states.map(_mapper.stateToValue).toList();
  }

  String _tripPath(String tripId) {
    return 'trips/$tripId';
  }
}
