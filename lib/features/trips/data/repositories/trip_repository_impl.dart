import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/functions_service.dart';
import '../../../../core/data/network/queued_write_executor.dart';
import '../../../../core/data/firebase/validation/firestore_write_action.dart';
import '../../domain/entities/client_trip_filter.dart';
import '../../domain/entities/client_trip_status.dart';
import '../../domain/entities/trip.dart';
import '../../domain/entities/trip_date_range.dart';
import '../../domain/entities/trip_metering_snapshot.dart';
import '../../domain/entities/trip_payment_status.dart';
import '../../domain/entities/trip_state.dart';
import '../../domain/entities/trip_extension_status.dart';
import '../../domain/entities/trip_cancellation_actor.dart';
import '../../domain/entities/trip_cancellation_type.dart';
import '../../domain/entities/trip_surcharge_status.dart';
import '../../domain/entities/trip_event_type.dart';
import '../../domain/repositories/trip_repository.dart';
import '../mappers/trip_firestore_mapper.dart';

class TripRepositoryImpl implements TripRepository {
  TripRepositoryImpl(
    this._firestoreService,
    this._mapper,
    this._functionsService,
    this._writeExecutor,
  );

  final FirestoreService _firestoreService;
  final TripFirestoreMapper _mapper;
  final FunctionsService _functionsService;
  final QueuedWriteExecutor _writeExecutor;
  static const Set<TripState> _activeTripStatesForDriver = {
    TripState.driverAccepted,
    TripState.driverEnRoute,
    TripState.driverArrived,
    TripState.inTrip,
    TripState.arrivedDestination,
    TripState.extensionWindow,
    TripState.completed,
    TripState.chargeApplied,
    TripState.cancelledByClient,
    TripState.cancelledByDriver,
    TripState.noShow,
  };
  static const Set<TripState> _activeTripStatesForClient = {
    TripState.driverAssignedWaitingAcceptance,
    TripState.driverAccepted,
    TripState.driverEnRoute,
    TripState.driverArrived,
    TripState.inTrip,
    TripState.arrivedDestination,
    TripState.extensionWindow,
    TripState.completed,
    TripState.chargeApplied,
    TripState.noDriversAvailable,
    TripState.cancelledByClient,
    TripState.cancelledByDriver,
    TripState.noShow,
  };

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
    developer.log(
      'A solicitar criação de viagem no servidor.',
      name: 'TripRepositoryImpl',
    );
    return _writeExecutor.execute(
      description: 'Criar viagem ${trip.id} via função',
      action: () => _functionsService.call<Map<String, dynamic>>(
        name: 'requestTrip',
        parameters: {
          'tripId': trip.id,
          'tripData': _mapper.toCallablePayload(trip),
        },
      ),
    );
  }

  @override
  Stream<Trip?> watchTripById(String tripId) {
    final path = _tripPath(tripId);
    developer.log(
      'A observar viagem em $path.',
      name: 'TripRepositoryImpl',
    );
    return _firestoreService.streamDocument(
      path: path,
      fromFirestore: (json) => _mapper.fromJson(json, id: tripId),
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
              .where(
                'status',
                isEqualTo: 'DRIVER_ASSIGNED_WAITING_ACCEPTANCE',
              )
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
              .orderBy('updatedAt', descending: true)
              .limit(5),
          fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
        )
        .map((trips) => _resolveActiveTrip(trips, _activeTripStatesForDriver));
  }

  @override
  Stream<Trip?> watchActiveTripForClient(String clientId) {
    developer.log(
      'A observar viagem ativa do cliente $clientId.',
      name: 'TripRepositoryImpl',
    );
    return _firestoreService
        .streamCollection<Trip>(
          path: 'trips',
          queryBuilder: (collection) => collection
              .where('clientId', isEqualTo: clientId)
              .orderBy('updatedAt', descending: true)
              .limit(5),
          fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
        )
        .map((trips) => _resolveActiveTrip(trips, _activeTripStatesForClient));
  }

  Trip? _resolveActiveTrip(
    List<Trip> trips,
    Set<TripState> allowedStates,
  ) {
    for (final trip in trips) {
      if (allowedStates.contains(trip.state)) {
        return trip;
      }
    }
    return null;
  }

  @override
  Future<void> updateTripStatus({
    required String tripId,
    required TripState state,
    String? actorId,
    String? reason,
    String? assignedDriverId,
    int? assignmentAttempt,
  }) {
    final path = _tripPath(tripId);
    developer.log(
      'A atualizar estado da viagem em $path para $state.',
      name: 'TripRepositoryImpl',
    );
    if (state == TripState.completed) {
      developer.log(
        'A marcar pagamento pendente para a viagem $tripId.',
        name: 'TripRepositoryImpl',
      );
    }
    if (state == TripState.driverAccepted || state == TripState.driverDeclined) {
      if (actorId == null) {
        throw StateError('ActorId is required for $state');
      }
      return _firestoreService.runTransaction((transaction) async {
        final docRef = _firestoreService.document(path);
        final snapshot = await transaction.get(docRef);
        if (!snapshot.exists) {
          developer.log(
            'Documento inexistente para atualização em $path.',
            name: 'TripRepositoryImpl',
          );
          throw StateError('Trip not found');
        }
        final data = snapshot.data();
        if (data == null) {
          developer.log(
            'Dados vazios para atualização em $path.',
            name: 'TripRepositoryImpl',
          );
          throw StateError('Trip data missing');
        }
        final currentState = _mapper.fromJson(data, id: tripId).state;
        final assignedDriver = data['assignedDriverId']?.toString();
        if (currentState != TripState.driverAssignedWaitingAcceptance) {
          developer.log(
            'Transição ignorada ($currentState -> $state) em $path.',
            name: 'TripRepositoryImpl',
          );
          throw StateError('Invalid trip state transition');
        }
        if (assignedDriver != actorId) {
          developer.log(
            'Motorista não autorizado para atualização em $path.',
            name: 'TripRepositoryImpl',
          );
          throw StateError('Driver not assigned');
        }
        final updatePayload = {
          'status': _mapper.stateToValue(state),
          if (reason != null) 'driverDeclineReason': reason,
          if (assignedDriverId != null) 'assignedDriverId': assignedDriverId,
          if (assignmentAttempt != null)
            'assignmentAttempts': assignmentAttempt,
          'updatedAt': FieldValue.serverTimestamp(),
          if (state == TripState.driverAccepted)
            'acceptedAt': FieldValue.serverTimestamp(),
          if (state == TripState.driverAccepted) 'acceptedDriverId': actorId,
          if (state == TripState.driverDeclined)
            'driverDeclinedAt': FieldValue.serverTimestamp(),
          if (state == TripState.driverDeclined) 'declinedByDriverId': actorId,
        };
        _firestoreService.validateWrite(
          path: path,
          data: updatePayload,
          action: FirestoreWriteAction.update,
        );
        transaction.update(docRef, updatePayload);
      });
    }
    return _firestoreService
        .updateDocument(
      path: path,
      data: {
        'status': _mapper.stateToValue(state),
        if (reason != null) 'driverDeclineReason': reason,
        if (assignedDriverId != null) 'assignedDriverId': assignedDriverId,
        if (assignmentAttempt != null) 'assignmentAttempts': assignmentAttempt,
        'updatedAt': FieldValue.serverTimestamp(),
        if (state == TripState.driverAssignedWaitingAcceptance)
          'driverAssignedAt': FieldValue.serverTimestamp(),
        if (state == TripState.driverAccepted)
          'acceptedAt': FieldValue.serverTimestamp(),
        if (state == TripState.driverAccepted && actorId != null)
          'acceptedDriverId': actorId,
        if (state == TripState.driverEnRoute)
          'driverEnRouteAt': FieldValue.serverTimestamp(),
        if (state == TripState.driverArrived)
          'arrivedAt': FieldValue.serverTimestamp(),
        if (state == TripState.inTrip)
          'startedAt': FieldValue.serverTimestamp(),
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
        if (state == TripState.driverDeclined && actorId != null)
          'declinedByDriverId': actorId,
        if (state == TripState.completed) ...{
          'paymentStatus':
              _mapper.paymentStatusToValue(TripPaymentStatus.pending),
          'paymentPendingAt': FieldValue.serverTimestamp(),
          'paymentPaidAt': FieldValue.delete(),
          'paymentFailedAt': FieldValue.delete(),
        },
        if (state == TripState.chargeApplied) ...{
          'paymentStatus': _mapper.paymentStatusToValue(TripPaymentStatus.paid),
          'paymentPaidAt': FieldValue.serverTimestamp(),
          'paymentFailedAt': FieldValue.delete(),
        },
      },
    )
        .then((_) {
      if (state == TripState.completed) {
        developer.log(
          'Pagamento pendente marcado para $tripId.',
          name: 'TripRepositoryImpl',
        );
      } else if (state == TripState.chargeApplied) {
        developer.log(
          'Pagamento marcado como pago para $tripId.',
          name: 'TripRepositoryImpl',
        );
      }
    });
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
    final cancellationState = _cancellationState(actor, type);
    developer.log(
      'A cancelar viagem em $path por $actor ($cancellationState).',
      name: 'TripRepositoryImpl',
    );
    return _firestoreService.runTransaction((transaction) async {
      final docRef = _firestoreService.document(path);
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) {
        developer.log(
          'Documento inexistente para cancelamento em $path.',
          name: 'TripRepositoryImpl',
        );
        throw StateError('Trip not found');
      }
      final data = snapshot.data();
      if (data == null) {
        developer.log(
          'Dados vazios para cancelamento em $path.',
          name: 'TripRepositoryImpl',
        );
        throw StateError('Trip data missing');
      }
      final currentState = _mapper.fromJson(data, id: tripId).state;
      final eventId =
          _firestoreService.generateDocumentId('tripEvents/$tripId/events');
      final eventRef = _firestoreService.document(
        _eventPath(tripId, eventId),
      );

      final tripPayload = {
        'status': _mapper.stateToValue(cancellationState),
        'cancelledAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'cancellation': {
          'actor': _mapper.cancellationActorToValue(actor),
          'type': _mapper.cancellationTypeToValue(type),
          'feeCents': feeCents,
          if (reason != null && reason.isNotEmpty) 'reason': reason,
        },
      };
      _firestoreService.validateWrite(
        path: path,
        data: tripPayload,
        action: FirestoreWriteAction.update,
      );
      transaction.update(docRef, tripPayload);

      final eventPayload = {
        'fromState': _eventStateToValue(currentState),
        'toState': _eventStateToValue(cancellationState),
        'actorId': _mapper.cancellationActorToValue(actor),
        'eventType': _eventTypeToValue(TripEventType.stateTransition),
        'createdAt': FieldValue.serverTimestamp(),
      };
      _firestoreService.validateWrite(
        path: _eventPath(tripId, eventId),
        data: eventPayload,
        action: FirestoreWriteAction.create,
      );
      transaction.set(eventRef, eventPayload);
    });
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
  Future<void> proposeTripSurcharge({
    required Trip trip,
    required String driverId,
    required int amountCents,
    required String reason,
  }) {
    final tripId = trip.id;
    developer.log(
      'A propor sobretaxa na viagem $tripId.',
      name: 'TripRepositoryImpl',
    );
    return _writeExecutor.execute(
      description: 'Propor sobretaxa $tripId',
      action: () => _firestoreService.runBatch((batch) async {
        final tripRef = _firestoreService.document(_tripPath(tripId));
        final eventId =
            _firestoreService.generateDocumentId('tripEvents/$tripId/events');
        final eventRef = _firestoreService.document(
          _eventPath(tripId, eventId),
        );
        final auditId = _firestoreService.generateDocumentId('audit');
        final auditRef = _firestoreService.document('audit/$auditId');
        final beforeValues = {
          'status': _surchargeStatusToValue(trip.surchargeRequest.status),
          'amountCents': trip.surchargeRequest.amountCents,
        };
        final afterValues = {
          'status': _surchargeStatusToValue(TripSurchargeStatus.requested),
          'amountCents': amountCents,
        };

        final tripPayload = {
          'manualSurcharge': {
            'status': _surchargeStatusToValue(TripSurchargeStatus.requested),
            'amountCents': amountCents,
            'reason': reason,
            'requestedAt': FieldValue.serverTimestamp(),
            'respondedAt': FieldValue.delete(),
            'requestedBy': driverId,
            'respondedBy': FieldValue.delete(),
          },
          'updatedAt': FieldValue.serverTimestamp(),
        };
        _firestoreService.validateWrite(
          path: _tripPath(tripId),
          data: tripPayload,
          action: FirestoreWriteAction.update,
        );
        batch.update(tripRef, tripPayload);

        final eventPayload = {
          'fromState': _eventStateToValue(trip.state),
          'toState': _eventStateToValue(trip.state),
          'actorId': driverId,
          'eventType': _eventTypeToValue(TripEventType.surchargeProposed),
          'metadata': {
            'amountCents': amountCents,
            'reason': reason,
          },
          'createdAt': FieldValue.serverTimestamp(),
        };
        _firestoreService.validateWrite(
          path: _eventPath(tripId, eventId),
          data: eventPayload,
          action: FirestoreWriteAction.create,
        );
        batch.set(eventRef, eventPayload);

        final auditPayload = {
          'actionType': 'trip_surcharge',
          'adminId': driverId,
          'adminName': driverId,
          'reason': reason,
          'before': beforeValues,
          'after': afterValues,
          'subject': tripId,
          'createdAt': FieldValue.serverTimestamp(),
        };
        _firestoreService.validateWrite(
          path: 'audit/$auditId',
          data: auditPayload,
          action: FirestoreWriteAction.create,
        );
        batch.set(auditRef, auditPayload);
      }),
    );
  }

  @override
  Future<void> respondTripSurcharge({
    required Trip trip,
    required String clientId,
    required bool isApproved,
  }) {
    final tripId = trip.id;
    final status = isApproved
        ? TripSurchargeStatus.approved
        : TripSurchargeStatus.rejected;
    developer.log(
      'Cliente a responder à sobretaxa na viagem $tripId com $status.',
      name: 'TripRepositoryImpl',
    );
    return _writeExecutor.execute(
      description: 'Responder sobretaxa $tripId',
      action: () => _firestoreService.runBatch((batch) async {
        final tripRef = _firestoreService.document(_tripPath(tripId));
        final eventId =
            _firestoreService.generateDocumentId('tripEvents/$tripId/events');
        final eventRef = _firestoreService.document(
          _eventPath(tripId, eventId),
        );
        final auditId = _firestoreService.generateDocumentId('audit');
        final auditRef = _firestoreService.document('audit/$auditId');
        final beforeValues = {
          'status': _surchargeStatusToValue(trip.surchargeRequest.status),
          'amountCents': trip.surchargeRequest.amountCents,
        };
        final afterValues = {
          'status': _surchargeStatusToValue(status),
          'amountCents': trip.surchargeRequest.amountCents,
        };
        final reason = isApproved
            ? 'Aprovado pelo cliente'
            : 'Rejeitado pelo cliente';

        final tripPayload = {
          'manualSurcharge': {
            'status': _surchargeStatusToValue(status),
            'amountCents': trip.surchargeRequest.amountCents,
            if (trip.surchargeRequest.reason != null)
              'reason': trip.surchargeRequest.reason,
            if (trip.surchargeRequest.requestedAt != null)
              'requestedAt': trip.surchargeRequest.requestedAt,
            'respondedAt': FieldValue.serverTimestamp(),
            if (trip.surchargeRequest.requestedBy != null)
              'requestedBy': trip.surchargeRequest.requestedBy,
            'respondedBy': clientId,
          },
          'updatedAt': FieldValue.serverTimestamp(),
        };
        _firestoreService.validateWrite(
          path: _tripPath(tripId),
          data: tripPayload,
          action: FirestoreWriteAction.update,
        );
        batch.update(tripRef, tripPayload);

        final eventPayload = {
          'fromState': _eventStateToValue(trip.state),
          'toState': _eventStateToValue(trip.state),
          'actorId': clientId,
          'eventType': _eventTypeToValue(
            isApproved
                ? TripEventType.surchargeApproved
                : TripEventType.surchargeRejected,
          ),
          'metadata': {
            'amountCents': trip.surchargeRequest.amountCents,
            'reason': trip.surchargeRequest.reason,
            'approved': isApproved,
          },
          'createdAt': FieldValue.serverTimestamp(),
        };
        _firestoreService.validateWrite(
          path: _eventPath(tripId, eventId),
          data: eventPayload,
          action: FirestoreWriteAction.create,
        );
        batch.set(eventRef, eventPayload);

        final auditPayload = {
          'actionType': 'trip_surcharge',
          'adminId': clientId,
          'adminName': clientId,
          'reason': reason,
          'before': beforeValues,
          'after': afterValues,
          'subject': tripId,
          'createdAt': FieldValue.serverTimestamp(),
        };
        _firestoreService.validateWrite(
          path: 'audit/$auditId',
          data: auditPayload,
          action: FirestoreWriteAction.create,
        );
        batch.set(auditRef, auditPayload);
      }),
    );
  }

  @override
  Future<void> requestTripPaymentRetry({
    required String tripId,
    required String actorId,
  }) {
    developer.log(
      'A pedir novo processamento de pagamento para a viagem $tripId.',
      name: 'TripRepositoryImpl',
    );
    return _writeExecutor.execute(
      description: 'Reprocessar pagamento da viagem $tripId via função',
      action: () => _functionsService.call<Map<String, dynamic>>(
        name: 'retryTripPayment',
        parameters: {
          'tripId': tripId,
        },
      ).then((_) {
        developer.log(
          'Pedido de reprocessamento enviado para $tripId.',
          name: 'TripRepositoryImpl',
        );
      }),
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

  @override
  Future<void> submitTripRating({
    required String tripId,
    required int stars,
    String? feedback,
    required String clientId,
  }) {
    final path = _tripPath(tripId);
    final trimmedFeedback = feedback?.trim();
    developer.log(
      'Cliente a avaliar viagem $tripId com $stars estrelas.',
      name: 'TripRepositoryImpl',
      level: 1000,
    );
    return _writeExecutor.execute(
      description: 'Avaliar viagem $tripId',
      action: () => _firestoreService.updateDocument(
        path: path,
        data: {
          'rating': {
            'stars': stars,
            if (trimmedFeedback != null && trimmedFeedback.isNotEmpty)
              'feedback': trimmedFeedback,
            'clientId': clientId,
            'createdAt': FieldValue.serverTimestamp(),
          },
          'updatedAt': FieldValue.serverTimestamp(),
        },
      ),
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
          TripState.driverAssignedWaitingAcceptance,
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
          TripState.noDriversAvailable,
          TripState.cancelledByClient,
          TripState.cancelledByDriver,
          TripState.noShow,
        ]);
        break;
    }
    return states.map(_mapper.stateToValue).toList();
  }

  String _tripPath(String tripId) {
    return 'trips/$tripId';
  }

  String _eventPath(String tripId, String eventId) {
    return 'tripEvents/$tripId/events/$eventId';
  }

  String _surchargeStatusToValue(TripSurchargeStatus status) {
    switch (status) {
      case TripSurchargeStatus.none:
        return 'none';
      case TripSurchargeStatus.requested:
        return 'requested';
      case TripSurchargeStatus.approved:
        return 'approved';
      case TripSurchargeStatus.rejected:
        return 'rejected';
    }
  }

  String _eventTypeToValue(TripEventType type) {
    switch (type) {
      case TripEventType.stateTransition:
        return 'state_transition';
      case TripEventType.surchargeProposed:
        return 'surcharge_proposed';
      case TripEventType.surchargeApproved:
        return 'surcharge_approved';
      case TripEventType.surchargeRejected:
        return 'surcharge_rejected';
    }
  }

  String _eventStateToValue(TripState state) {
    switch (state) {
      case TripState.requested:
        return 'requested';
      case TripState.driverAssignedWaitingAcceptance:
        return 'driver_assigned_waiting_acceptance';
      case TripState.driverAccepted:
        return 'driver_accepted';
      case TripState.driverEnRoute:
        return 'driver_en_route';
      case TripState.driverDeclined:
        return 'driver_declined';
      case TripState.noDriversAvailable:
        return 'no_drivers_available';
      case TripState.driverArrived:
        return 'driver_arrived';
      case TripState.inTrip:
        return 'in_trip';
      case TripState.arrivedDestination:
        return 'arrived_destination';
      case TripState.extensionWindow:
        return 'extension_window';
      case TripState.completed:
        return 'completed';
      case TripState.chargeApplied:
        return 'charge_applied';
      case TripState.cancelledByClient:
        return 'cancelled_by_client';
      case TripState.cancelledByDriver:
        return 'cancelled_by_driver';
      case TripState.noShow:
        return 'no_show';
    }
  }

  TripState _cancellationState(
    TripCancellationActor actor,
    TripCancellationType type,
  ) {
    if (type == TripCancellationType.noShow) {
      return TripState.noShow;
    }
    if (type == TripCancellationType.driver ||
        actor == TripCancellationActor.driver) {
      return TripState.cancelledByDriver;
    }
    return TripState.cancelledByClient;
  }
}
