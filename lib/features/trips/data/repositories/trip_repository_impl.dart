import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/functions_service.dart';
import '../../../../core/data/network/queued_write_executor.dart';
import '../../../../core/data/network/queued_write_criticality.dart';
import '../../../../core/domain/entities/sort_order.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../domain/entities/client_trip_filter.dart';
import '../../domain/entities/client_trip_status.dart';
import '../../domain/entities/driver_trip_filter.dart';
import '../../domain/entities/operational_trip_filter.dart';
import '../../domain/entities/post_charge_extension_action_result.dart';
import '../../domain/entities/trip.dart';
import '../../domain/entities/trip_date_range.dart';
import '../../domain/entities/trip_list_page.dart';
import '../../domain/entities/trip_metering_snapshot.dart';
import '../../domain/entities/trip_phase.dart';
import '../../domain/entities/trip_post_charge_extension_closed_reason.dart';
import '../../domain/entities/trip_post_charge_extension_error_code.dart';
import '../../domain/entities/trip_state.dart';
import '../../domain/entities/trip_cancellation_actor.dart';
import '../../domain/entities/trip_cancellation_type.dart';
import '../../domain/exceptions/trip_request_exceptions.dart';
import '../../domain/repositories/trip_repository.dart';
import '../../domain/usecases/derive_trip_phase.dart';
import 'trip_active_status_query.dart';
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
  static const DeriveTripPhase _deriveTripPhase = DeriveTripPhase();

  @override
  Future<Trip?> fetchTrip(String tripId) {
    final path = _tripPath(tripId);
    developer.log('A obter viagem em $path.', name: 'TripRepositoryImpl');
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
      criticality: QueuedWriteCriticality.requiresOnlineNow,
      action: () async {
        try {
          await _functionsService.call<Map<String, dynamic>>(
            name: 'requestTrip',
            parameters: {
              'tripId': trip.id,
              'tripData': _mapper.toCallablePayload(trip),
            },
          );
        } on FirebaseFunctionsException catch (error, stackTrace) {
          final mapped = _mapRequestTripException(error);
          developer.log(
            'Erro tipado ao criar viagem: $mapped',
            name: 'TripRepositoryImpl',
            stackTrace: stackTrace,
          );
          throw mapped;
        }
      },
    );
  }

  @override
  Stream<Trip?> watchTripById(String tripId) {
    final path = _tripPath(tripId);
    developer.log('A observar viagem em $path.', name: 'TripRepositoryImpl');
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
              .where('status', isEqualTo: 'DRIVER_ASSIGNED_WAITING_ACCEPTANCE')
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
    return _watchRuntimeTripPointer(
      userId: driverId,
      pointerField: 'activeDriverTripId',
      fallback: () => _firestoreService
          .streamCollection<Trip>(
            path: 'trips',
            queryBuilder: (collection) => collection
                .where('assignedDriverId', isEqualTo: driverId)
                .where(
                  'status',
                  whereIn: TripActiveStatusQuery.driverStatuses,
                )
                .orderBy('updatedAt', descending: true)
                .limit(1),
            fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
          )
          .map((trips) => _resolveDriverActiveTrip(trips)),
    );
  }

  @override
  Stream<Trip?> watchActiveTripForClient(String clientId) {
    developer.log(
      'A observar viagem ativa do cliente $clientId.',
      name: 'TripRepositoryImpl',
    );
    return _watchRuntimeTripPointer(
      userId: clientId,
      pointerField: 'activeClientTripId',
      fallback: () => _firestoreService
          .streamCollection<Trip>(
            path: 'trips',
            queryBuilder: (collection) => collection
                .where('clientId', isEqualTo: clientId)
                .where(
                  'status',
                  whereIn: TripActiveStatusQuery.clientStatuses,
                )
                .orderBy('updatedAt', descending: true)
                .limit(1),
            fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
          )
          .map((trips) => _resolveClientActiveTrip(trips)),
    );
  }

  @override
  Stream<Trip?> watchActivePostChargeExtensionForClient(String clientId) {
    developer.log(
      'A observar extensão pós-cobrança ativa do cliente $clientId.',
      name: 'TripRepositoryImpl',
    );
    return _watchRuntimeTripPointer(
      userId: clientId,
      pointerField: 'activePostChargeExtensionTripId',
      fallback: () => _firestoreService
          .streamCollection<Trip>(
            path: 'trips',
            queryBuilder: (collection) => collection
                .where('clientId', isEqualTo: clientId)
                .where('postChargeExtension.isActive', isEqualTo: true)
                .orderBy('updatedAt', descending: true)
                .limit(1),
            fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
          )
          .map((trips) => trips.isEmpty ? null : trips.first),
    ).map(_resolveActivePostChargeExtensionTrip);
  }

  @override
  Stream<Trip?> watchActivePostChargeExtensionForDriver(String driverId) {
    developer.log(
      'A observar extensão pós-cobrança ativa do motorista $driverId.',
      name: 'TripRepositoryImpl',
    );
    return _watchRuntimeTripPointer(
      userId: driverId,
      pointerField: 'activePostChargeExtensionTripId',
      fallback: () => _firestoreService
          .streamCollection<Trip>(
            path: 'trips',
            queryBuilder: (collection) => collection
                .where('assignedDriverId', isEqualTo: driverId)
                .where('postChargeExtension.isActive', isEqualTo: true)
                .orderBy('updatedAt', descending: true)
                .limit(1),
            fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
          )
          .map((trips) => trips.isEmpty ? null : trips.first),
    ).map(_resolveActivePostChargeExtensionTrip);
  }

  Stream<Trip?> _watchRuntimeTripPointer({
    required String userId,
    required String pointerField,
    required Stream<Trip?> Function() fallback,
  }) {
    return _firestoreService
        .streamDocument<Map<String, dynamic>>(
          path: 'userRuntime/$userId',
          fromFirestore: (json) => json,
        )
        .asyncExpand((runtime) {
          final tripId = runtime?[pointerField]?.toString().trim() ?? '';
          if (tripId.isEmpty) {
            return fallback();
          }
          return watchTripById(tripId);
        });
  }

  Trip? _resolveClientActiveTrip(List<Trip> trips) {
    for (final trip in trips) {
      final phase = _deriveTripPhase(trip);
      if (phase != TripPhase.finalized) {
        return trip;
      }
    }
    return null;
  }

  Trip? _resolveDriverActiveTrip(List<Trip> trips) {
    for (final trip in trips) {
      final phase = _deriveTripPhase(trip);
      if (phase == TripPhase.inProgress ||
          phase == TripPhase.postTripPendingPayment) {
        return trip;
      }
    }
    return null;
  }

  Trip? _resolveActivePostChargeExtensionTrip(Trip? trip) {
    if (trip == null) {
      return null;
    }
    if (trip.state != TripState.chargeApplied ||
        !trip.postChargeExtension.isActive) {
      developer.log(
        'Extensão pós-cobrança ignorada por estado incompatível '
        '(trip=${trip.id}, state=${trip.state.name}, '
        'active=${trip.postChargeExtension.isActive}).',
        name: 'TripRepositoryImpl',
        level: 1000,
      );
      return null;
    }
    return trip;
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
    developer.log(
      'A atualizar estado da viagem $tripId para $state via callable.',
      name: 'TripRepositoryImpl',
    );
    return _writeExecutor.execute(
      description: 'Transição de estado da viagem $tripId via função',
      criticality: QueuedWriteCriticality.requiresOnlineNow,
      action: () => _functionsService.call<Map<String, dynamic>>(
        name: 'transitionTripState',
        parameters: {
          'tripId': tripId,
          'targetStatus': _mapper.stateToValue(state),
          if (actorId != null) 'actorId': actorId,
          if (reason != null) 'reason': reason,
          if (assignedDriverId != null) 'assignedDriverId': assignedDriverId,
          if (assignmentAttempt != null) 'assignmentAttempt': assignmentAttempt,
        },
      ),
    );
  }

  @override
  Future<void> cancelTrip({
    required String tripId,
    required TripCancellationActor actor,
    required TripCancellationType type,
    required Money fee,
    String? reason,
  }) {
    developer.log(
      'A cancelar viagem $tripId por $actor via callable.',
      name: 'TripRepositoryImpl',
    );
    return _writeExecutor.execute(
      description: 'Cancelar viagem $tripId via função',
      criticality: QueuedWriteCriticality.requiresOnlineNow,
      action: () => _functionsService.call<Map<String, dynamic>>(
        name: 'cancelTrip',
        parameters: {
          'tripId': tripId,
          'actor': _mapper.cancellationActorToValue(actor),
          'type': _mapper.cancellationTypeToValue(type),
          'fee': fee.toJson(),
          if (reason != null && reason.isNotEmpty) 'reason': reason,
        },
      ),
    );
  }

  @override
  Future<void> updateTripMeteringSnapshot({
    required String tripId,
    required TripMeteringSnapshot snapshot,
  }) {
    final path = '${_tripPath(tripId)}/metering/current';
    developer.log(
      'A atualizar metering da viagem em $path.',
      name: 'TripRepositoryImpl',
    );
    return _firestoreService.setDocument<Map<String, dynamic>>(
      path: path,
      value: _mapper.toMeteringSnapshotJson(snapshot),
      toFirestore: (value) => value,
      options: SetOptions(merge: true),
    );
  }

  @override
  Future<PostChargeExtensionActionResult> requestTripExtension({
    required String tripId,
    int? durationMinutes,
  }) async {
    developer.log(
      'A pedir extensão para a viagem $tripId via callable.',
      name: 'TripRepositoryImpl',
    );
    Map<String, dynamic>? response;
    await _writeExecutor.execute(
      description: 'Pedir extensão da viagem $tripId via função',
      criticality: QueuedWriteCriticality.requiresOnlineNow,
      action: () async {
        response = await _functionsService.call<Map<String, dynamic>>(
          name: 'requestTripExtension',
          parameters: {
            'tripId': tripId,
            if (durationMinutes != null) 'durationMinutes': durationMinutes,
          },
        );
      },
    );
    return _parsePostChargeExtensionActionResult(
      tripId: tripId,
      callableName: 'requestTripExtension',
      response: response,
    );
  }

  @override
  Future<PostChargeExtensionActionResult> respondTripExtension({
    required String tripId,
    required bool isAccepted,
  }) async {
    developer.log(
      'A responder ao pedido de extensão em $tripId via callable.',
      name: 'TripRepositoryImpl',
    );
    Map<String, dynamic>? response;
    await _writeExecutor.execute(
      description: 'Responder extensão da viagem $tripId via função',
      criticality: QueuedWriteCriticality.requiresOnlineNow,
      action: () async {
        response = await _functionsService.call<Map<String, dynamic>>(
          name: 'respondTripExtension',
          parameters: {'tripId': tripId, 'isAccepted': isAccepted},
        );
      },
    );
    return _parsePostChargeExtensionActionResult(
      tripId: tripId,
      callableName: 'respondTripExtension',
      response: response,
    );
  }

  @override
  Future<PostChargeExtensionActionResult> closeTripExtensionFlow({
    required String tripId,
  }) async {
    developer.log(
      'Cliente a fechar loop de extensão em $tripId via callable.',
      name: 'TripRepositoryImpl',
    );
    Map<String, dynamic>? response;
    await _writeExecutor.execute(
      description: 'Fechar loop de extensão $tripId via função',
      criticality: QueuedWriteCriticality.requiresOnlineNow,
      action: () async {
        response = await _functionsService.call<Map<String, dynamic>>(
          name: 'closeTripExtensionFlow',
          parameters: {'tripId': tripId},
        );
      },
    );
    return _parsePostChargeExtensionActionResult(
      tripId: tripId,
      callableName: 'closeTripExtensionFlow',
      response: response,
    );
  }

  @override
  Future<PostChargeExtensionActionResult> endTripExtensionEarly({
    required String tripId,
  }) async {
    developer.log(
      'Cliente a terminar extensão antecipadamente em $tripId via callable.',
      name: 'TripRepositoryImpl',
    );
    Map<String, dynamic>? response;
    await _writeExecutor.execute(
      description: 'Terminar extensão antecipadamente $tripId via função',
      criticality: QueuedWriteCriticality.requiresOnlineNow,
      action: () async {
        response = await _functionsService.call<Map<String, dynamic>>(
          name: 'endTripExtensionEarly',
          parameters: {'tripId': tripId},
        );
      },
    );
    return _parsePostChargeExtensionActionResult(
      tripId: tripId,
      callableName: 'endTripExtensionEarly',
      response: response,
    );
  }

  @override
  Future<void> proposeTripSurcharge({
    required Trip trip,
    required String driverId,
    required Money amount,
    required String reason,
  }) {
    final tripId = trip.id;
    developer.log(
      'A propor sobretaxa na viagem $tripId.',
      name: 'TripRepositoryImpl',
    );
    return _writeExecutor.execute(
      description: 'Propor sobretaxa $tripId via função',
      criticality: QueuedWriteCriticality.requiresOnlineNow,
      action: () => _functionsService.call<Map<String, dynamic>>(
        name: 'handleTripFinancialAction',
        parameters: {
          'tripId': tripId,
          'action': 'propose_surcharge',
          'driverId': driverId,
          'amount': amount.toJson(),
          'reason': reason,
        },
      ),
    );
  }

  @override
  Future<void> respondTripSurcharge({
    required Trip trip,
    required String clientId,
    required bool isApproved,
  }) {
    final tripId = trip.id;
    final statusLabel = isApproved ? 'approved' : 'rejected';
    developer.log(
      'Cliente a responder à sobretaxa na viagem $tripId com $statusLabel.',
      name: 'TripRepositoryImpl',
    );
    return _writeExecutor.execute(
      description: 'Responder sobretaxa $tripId via função',
      criticality: QueuedWriteCriticality.requiresOnlineNow,
      action: () => _functionsService.call<Map<String, dynamic>>(
        name: 'handleTripFinancialAction',
        parameters: {
          'tripId': tripId,
          'action': 'respond_surcharge',
          'clientId': clientId,
          'isApproved': isApproved,
        },
      ),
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
      criticality: QueuedWriteCriticality.requiresOnlineNow,
      action: () => _functionsService
          .call<Map<String, dynamic>>(
            name: 'handleTripFinancialAction',
            parameters: {
              'tripId': tripId,
              'action': 'retry_payment',
              'actorId': actorId,
            },
          )
          .then((_) {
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
  }) async {
    final trips = <Trip>[];
    String? cursorTripId;
    while (true) {
      final page = await fetchTripsForClientPage(
        clientId: clientId,
        filter: filter,
        cursorTripId: cursorTripId,
        pageSize: 20,
      );
      trips.addAll(page.trips);
      if (!page.hasMore || page.nextCursorTripId == null) {
        break;
      }
      cursorTripId = page.nextCursorTripId;
    }
    return trips;
  }

  @override
  Future<TripListPage> fetchTripsForClientPage({
    required String clientId,
    ClientTripFilter? filter,
    String? cursorTripId,
    int pageSize = 20,
  }) async {
    developer.log(
      'A obter viagens do cliente $clientId.',
      name: 'TripRepositoryImpl',
    );
    final cursorSnapshot = await _resolveCursorSnapshot(cursorTripId);
    final snapshot = await _firestoreService.getCollectionQuerySnapshot(
      path: 'trips',
      queryBuilder: (collection) {
        final isDescending = _isDescending(filter?.sortOrder);
        Query<Map<String, dynamic>> query = collection
            .where('clientId', isEqualTo: clientId)
            .orderBy('createdAt', descending: isDescending);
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
          query = query.where('createdAt', isLessThanOrEqualTo: range!.end);
        }
        if (cursorSnapshot != null) {
          query = query.startAfterDocument(cursorSnapshot);
        }
        return query.limit(pageSize);
      },
    );
    final trips = snapshot.docs
        .where((doc) => doc.data().isNotEmpty)
        .map((doc) => _mapper.fromJson(doc.data(), id: doc.id))
        .toList();
    return TripListPage(
      trips: trips,
      hasMore: trips.length == pageSize,
      nextCursorTripId: trips.isEmpty ? null : trips.last.id,
    );
  }

  @override
  Future<List<Trip>> fetchTripsForDriver({
    required String driverId,
    TripDateRange? dateRange,
    DriverTripFilter? filter,
  }) async {
    final trips = <Trip>[];
    String? cursorTripId;
    final effectiveFilter = filter ?? DriverTripFilter(dateRange: dateRange);
    while (true) {
      final page = await fetchTripsForDriverPage(
        driverId: driverId,
        filter: effectiveFilter,
        cursorTripId: cursorTripId,
        pageSize: 20,
      );
      trips.addAll(page.trips);
      if (!page.hasMore || page.nextCursorTripId == null) {
        break;
      }
      cursorTripId = page.nextCursorTripId;
    }
    return trips;
  }

  @override
  Future<TripListPage> fetchTripsForDriverPage({
    required String driverId,
    TripDateRange? dateRange,
    DriverTripFilter? filter,
    String? cursorTripId,
    int pageSize = 20,
  }) async {
    developer.log(
      'A obter viagens atribuídas ao motorista $driverId.',
      name: 'TripRepositoryImpl',
    );
    final cursorSnapshot = await _resolveCursorSnapshot(cursorTripId);
    final snapshot = await _firestoreService.getCollectionQuerySnapshot(
      path: 'trips',
      queryBuilder: (collection) {
        final effectiveFilter =
            filter ?? DriverTripFilter(dateRange: dateRange);
        final isDescending = _isDescending(effectiveFilter.sortOrder);
        Query<Map<String, dynamic>> query = collection
            .where('assignedDriverId', isEqualTo: driverId)
            .orderBy('createdAt', descending: isDescending);
        final statuses = _driverStatusFilter(effectiveFilter.status);
        if (statuses != null && statuses.isNotEmpty) {
          query = query.where('status', whereIn: statuses);
        }
        final range = effectiveFilter.dateRange;
        if (range?.start != null) {
          query = query.where(
            'createdAt',
            isGreaterThanOrEqualTo: range!.start,
          );
        }
        if (range?.end != null) {
          query = query.where('createdAt', isLessThanOrEqualTo: range!.end);
        }
        if (cursorSnapshot != null) {
          query = query.startAfterDocument(cursorSnapshot);
        }
        return query.limit(pageSize);
      },
    );
    final trips = snapshot.docs
        .where((doc) => doc.data().isNotEmpty)
        .map((doc) => _mapper.fromJson(doc.data(), id: doc.id))
        .toList();
    return TripListPage(
      trips: trips,
      hasMore: trips.length == pageSize,
      nextCursorTripId: trips.isEmpty ? null : trips.last.id,
    );
  }

  @override
  Future<List<Trip>> fetchOperationalTrips({
    TripDateRange? dateRange,
    OperationalTripFilter? filter,
  }) async {
    final trips = <Trip>[];
    String? cursorTripId;
    final effectiveFilter =
        filter ?? OperationalTripFilter(dateRange: dateRange);
    while (true) {
      final page = await fetchOperationalTripsPage(
        filter: effectiveFilter,
        cursorTripId: cursorTripId,
        pageSize: 20,
      );
      trips.addAll(page.trips);
      if (!page.hasMore || page.nextCursorTripId == null) {
        break;
      }
      cursorTripId = page.nextCursorTripId;
    }
    return trips;
  }

  @override
  Future<TripListPage> fetchOperationalTripsPage({
    TripDateRange? dateRange,
    OperationalTripFilter? filter,
    String? cursorTripId,
    int pageSize = 20,
  }) async {
    developer.log(
      'A obter viagens operacionais para suporte.',
      name: 'TripRepositoryImpl',
    );
    final cursorSnapshot = await _resolveCursorSnapshot(cursorTripId);
    final snapshot = await _firestoreService.getCollectionQuerySnapshot(
      path: 'trips',
      queryBuilder: (collection) {
        final effectiveFilter =
            filter ?? OperationalTripFilter(dateRange: dateRange);
        final isDescending = _isDescending(effectiveFilter.sortOrder);
        Query<Map<String, dynamic>> query = collection.orderBy(
          'createdAt',
          descending: isDescending,
        );
        final statuses = _operationalStatusFilter(effectiveFilter.status);
        if (statuses != null && statuses.isNotEmpty) {
          query = query.where('status', whereIn: statuses);
        }
        final range = effectiveFilter.dateRange;
        if (range?.start != null) {
          query = query.where(
            'createdAt',
            isGreaterThanOrEqualTo: range!.start,
          );
        }
        if (range?.end != null) {
          query = query.where('createdAt', isLessThanOrEqualTo: range!.end);
        }
        if (cursorSnapshot != null) {
          query = query.startAfterDocument(cursorSnapshot);
        }
        return query.limit(pageSize);
      },
    );
    final trips = snapshot.docs
        .where((doc) => doc.data().isNotEmpty)
        .map((doc) => _mapper.fromJson(doc.data(), id: doc.id))
        .toList();
    return TripListPage(
      trips: trips,
      hasMore: trips.length == pageSize,
      nextCursorTripId: trips.isEmpty ? null : trips.last.id,
    );
  }

  @override
  Future<void> updateTripSupport({
    required String tripId,
    String? supportNote,
    String? supportStatus,
    required String supportUpdatedBy,
  }) {
    final path = _tripPath(tripId);
    final sanitizedNote = supportNote?.trim();
    final sanitizedStatus = supportStatus?.trim();
    developer.log(
      'A atualizar suporte da viagem $tripId.',
      name: 'TripRepositoryImpl',
    );
    return _writeExecutor.execute(
      description: 'Atualizar suporte da viagem $tripId',
      criticality: QueuedWriteCriticality.requiresOnlineNow,
      action: () => _firestoreService.updateDocument(
        path: path,
        data: {
          'supportNote': sanitizedNote ?? '',
          'supportStatus': sanitizedStatus ?? '',
          'supportUpdatedBy': supportUpdatedBy,
          'supportUpdatedAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
      ),
    );
  }

  @override
  Future<void> cancelTripByManagerSupport({
    required String tripId,
    required String reason,
  }) {
    developer.log(
      'Suporte a cancelar viagem $tripId via callable.',
      name: 'TripRepositoryImpl',
    );
    return _writeExecutor.execute(
      description: 'Cancelar viagem $tripId por suporte',
      criticality: QueuedWriteCriticality.requiresOnlineNow,
      action: () => _functionsService.call<Map<String, dynamic>>(
        name: 'cancelTrip',
        parameters: {
          'tripId': tripId,
          'actor': 'support',
          'type': 'support_cancel',
          'fee': const Money(
            amountMinor: 0,
            currency: CurrencyCode.eur,
          ).toJson(),
          'reason': reason.trim(),
        },
      ),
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
      case ClientTripStatus.current:
        states.addAll([
          TripState.inTrip,
          TripState.arrivedDestination,
          TripState.extensionWindow,
        ]);
      case ClientTripStatus.completed:
        states.addAll([
          TripState.completed,
          TripState.chargeApplied,
          TripState.noDriversAvailable,
          TripState.cancelledByClient,
          TripState.cancelledByDriver,
          TripState.noShow,
        ]);
    }
    return states.map(_mapper.stateToValue).toList();
  }

  List<String>? _driverStatusFilter(DriverTripStatusFilter status) {
    final states = <TripState>[];
    switch (status) {
      case DriverTripStatusFilter.all:
        return null;
      case DriverTripStatusFilter.completed:
        states.addAll(<TripState>[
          TripState.completed,
          TripState.chargeApplied,
        ]);
      case DriverTripStatusFilter.cancelled:
        states.addAll(<TripState>[
          TripState.cancelledByClient,
          TripState.cancelledByDriver,
          TripState.noShow,
          TripState.noDriversAvailable,
        ]);
    }
    return states.map(_mapper.stateToValue).toList(growable: false);
  }

  List<String>? _operationalStatusFilter(OperationalTripStatusFilter status) {
    final states = <TripState>[];
    switch (status) {
      case OperationalTripStatusFilter.all:
        return null;
      case OperationalTripStatusFilter.open:
        states.addAll(<TripState>[
          TripState.requested,
          TripState.driverAssignedWaitingAcceptance,
          TripState.driverAccepted,
          TripState.driverDeclined,
          TripState.driverEnRoute,
          TripState.driverArrived,
          TripState.inTrip,
          TripState.arrivedDestination,
          TripState.extensionWindow,
        ]);
      case OperationalTripStatusFilter.finalized:
        states.addAll(<TripState>[
          TripState.completed,
          TripState.chargeApplied,
          TripState.noDriversAvailable,
          TripState.cancelledByClient,
          TripState.cancelledByDriver,
          TripState.noShow,
        ]);
      case OperationalTripStatusFilter.cancelled:
        states.addAll(<TripState>[
          TripState.cancelledByClient,
          TripState.cancelledByDriver,
          TripState.noShow,
        ]);
      case OperationalTripStatusFilter.noDriversAvailable:
        states.add(TripState.noDriversAvailable);
    }
    return states.map(_mapper.stateToValue).toList(growable: false);
  }

  bool _isDescending(SortOrder? sortOrder) {
    return sortOrder != SortOrder.ascending;
  }

  Future<DocumentSnapshot<Map<String, dynamic>>?> _resolveCursorSnapshot(
    String? cursorTripId,
  ) async {
    final cursorId = cursorTripId?.trim();
    if (cursorId == null || cursorId.isEmpty) {
      return null;
    }
    final snapshot = await _firestoreService
        .document(_tripPath(cursorId))
        .get();
    if (!snapshot.exists) {
      return null;
    }
    return snapshot;
  }

  String _tripPath(String tripId) {
    return 'trips/$tripId';
  }

  Exception _mapRequestTripException(FirebaseFunctionsException error) {
    if (error.code == 'failed-precondition') {
      final details = _parseLimitExceededDetails(error.details);
      if (details != null) {
        return TripRequestLimitExceededException(details);
      }
    }
    return TripRequestSubmissionException(
      code: error.code,
      message: error.message ?? 'Não foi possível criar a viagem.',
    );
  }

  TripLimitExceededDetails? _parseLimitExceededDetails(Object? details) {
    if (details is! Map) {
      return null;
    }
    final map = Map<String, dynamic>.from(details);
    if (map['reason']?.toString() != 'LIMIT_EXCEEDED') {
      return null;
    }
    final currencyRaw = map['currency'];
    final balanceBeforeMinor = _asMinorInt(map['balanceBeforeMinor']);
    final debitAmountMinor = _asMinorInt(map['debitAmountMinor']);
    final balanceAfterMinor = _asMinorInt(map['balanceAfterMinor']);
    final creditLimitMinor = _asMinorInt(map['creditLimitMinor']);
    if (currencyRaw is! String ||
        balanceBeforeMinor == null ||
        debitAmountMinor == null ||
        balanceAfterMinor == null ||
        creditLimitMinor == null) {
      return null;
    }
    CurrencyCode currency;
    try {
      currency = CurrencyCode.fromCode(currencyRaw);
    } catch (_) {
      return null;
    }
    return TripLimitExceededDetails(
      operation: map['operation']?.toString() ?? 'request_trip',
      balanceBefore: Money(amountMinor: balanceBeforeMinor, currency: currency),
      debitAmount: Money(amountMinor: debitAmountMinor, currency: currency),
      balanceAfter: Money(amountMinor: balanceAfterMinor, currency: currency),
      creditLimit: Money(amountMinor: creditLimitMinor, currency: currency),
    );
  }

  int? _asMinorInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.round();
    }
    return null;
  }

  PostChargeExtensionActionResult _parsePostChargeExtensionActionResult({
    required String tripId,
    required String callableName,
    required Map<String, dynamic>? response,
  }) {
    final data = response ?? const <String, dynamic>{};
    final rawStatus = data['status']?.toString();
    final rawReason = data['reason']?.toString();
    final rawClosedReason = data['closedReason']?.toString();
    final rawErrorCode = data['errorCode']?.toString();
    final cycleIndex = _asMinorInt(data['cycleIndex']);
    final status = _mapPostChargeExtensionActionResultStatus(rawStatus);
    final closedReason = _parsePostChargeExtensionClosedReason(
      rawClosedReason ?? rawReason,
      callableName: callableName,
      tripId: tripId,
    );
    final errorCode = _parsePostChargeExtensionErrorCode(
      rawErrorCode,
      callableName: callableName,
      tripId: tripId,
    );
    if (status == PostChargeExtensionActionResultStatus.unknown) {
      developer.log(
        'Resposta de callable de extensão pós-cobrança sem status reconhecido '
        '(callable=$callableName, trip=$tripId, status=$rawStatus).',
        name: 'TripRepositoryImpl',
      );
    }
    return PostChargeExtensionActionResult(
      tripId: tripId,
      status: status,
      cycleIndex: cycleIndex,
      closedReason: closedReason,
      errorCode: errorCode,
      rawStatus: rawStatus,
      rawReason: rawReason,
    );
  }

  PostChargeExtensionActionResultStatus
  _mapPostChargeExtensionActionResultStatus(
    String? rawStatus,
  ) {
    switch (rawStatus) {
      case 'driverPending':
        return PostChargeExtensionActionResultStatus.driverPending;
      case 'active':
        return PostChargeExtensionActionResultStatus.active;
      case 'closed':
        return PostChargeExtensionActionResultStatus.closed;
      case 'charged':
        return PostChargeExtensionActionResultStatus.charged;
      case 'noop':
        return PostChargeExtensionActionResultStatus.noop;
      case 'submitted':
        return PostChargeExtensionActionResultStatus.submitted;
      default:
        return PostChargeExtensionActionResultStatus.unknown;
    }
  }

  TripPostChargeExtensionClosedReason? _parsePostChargeExtensionClosedReason(
    String? rawReason, {
    required String callableName,
    required String tripId,
  }) {
    switch (rawReason) {
      case null:
        return null;
      case 'client_closed':
        return TripPostChargeExtensionClosedReason.clientClosed;
      case 'declined_by_driver':
        return TripPostChargeExtensionClosedReason.declinedByDriver;
      case 'driver_unavailable':
        return TripPostChargeExtensionClosedReason.driverUnavailable;
      case 'driver_no_response_timeout':
        return TripPostChargeExtensionClosedReason.driverNoResponseTimeout;
      case 'charge_failed':
        return TripPostChargeExtensionClosedReason.chargeFailed;
      case 'max_cycles':
        return TripPostChargeExtensionClosedReason.maxCycles;
      default:
        developer.log(
          'Resposta de callable com reason não canónico '
          '(callable=$callableName, trip=$tripId, reason=$rawReason).',
          name: 'TripRepositoryImpl',
        );
        return null;
    }
  }

  TripPostChargeExtensionErrorCode? _parsePostChargeExtensionErrorCode(
    String? rawErrorCode, {
    required String callableName,
    required String tripId,
  }) {
    switch (rawErrorCode) {
      case null:
        return null;
      case 'credit_limit':
        return TripPostChargeExtensionErrorCode.creditLimit;
      case 'invalid_state':
        return TripPostChargeExtensionErrorCode.invalidState;
      case 'not_owner':
        return TripPostChargeExtensionErrorCode.notOwner;
      case 'role_mismatch':
        return TripPostChargeExtensionErrorCode.roleMismatch;
      case 'already_processed':
        return TripPostChargeExtensionErrorCode.alreadyProcessed;
      case 'duration_out_of_range':
        return TripPostChargeExtensionErrorCode.durationOutOfRange;
      case 'driver_unavailable':
        return TripPostChargeExtensionErrorCode.driverUnavailable;
      case 'driver_no_response_timeout':
        return TripPostChargeExtensionErrorCode.driverNoResponseTimeout;
      case 'payment_internal':
        return TripPostChargeExtensionErrorCode.paymentInternal;
      case 'validation_failed':
        return TripPostChargeExtensionErrorCode.validationFailed;
      default:
        developer.log(
          'Resposta de callable com errorCode não canónico '
          '(callable=$callableName, trip=$tripId, errorCode=$rawErrorCode).',
          name: 'TripRepositoryImpl',
        );
        return null;
    }
  }
}
