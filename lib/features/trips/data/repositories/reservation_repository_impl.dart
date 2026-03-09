import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/functions_service.dart';
import '../../../../core/domain/entities/sort_order.dart';
import '../../domain/entities/client_reservation_filter.dart';
import '../../domain/entities/reservation.dart';
import '../../domain/entities/recurring_reservation_series_cancel_request.dart';
import '../../domain/entities/recurring_reservation_series_request.dart';
import '../../domain/entities/recurring_reservation_series_result.dart';
import '../../domain/exceptions/reservation_fetch_exceptions.dart';
import '../../domain/repositories/reservation_repository.dart';
import '../mappers/reservation_firestore_mapper.dart';
import 'recurring_reservation_series_callable_repository.dart';

class ReservationRepositoryImpl implements ReservationRepository {
  ReservationRepositoryImpl(
    this._firestoreService,
    FunctionsService functionsService,
    this._mapper,
  ) : _recurringSeriesRepository = RecurringReservationSeriesCallableRepository(
        functionsService,
        _mapper,
      );

  final FirestoreService _firestoreService;
  final ReservationFirestoreMapper _mapper;
  final RecurringReservationSeriesCallableRepository _recurringSeriesRepository;

  @override
  Future<Reservation?> fetchReservation(String reservationId) {
    final path = _reservationPath(reservationId);
    developer.log(
      'A obter reserva em $path.',
      name: 'ReservationRepositoryImpl',
    );
    return _firestoreService.getDocument(
      path: path,
      fromFirestore: (json) => _mapper.fromJson(json, id: reservationId),
    );
  }

  @override
  Future<List<Reservation>> fetchReservationsForClient(
    String clientId, {
    ClientReservationFilter? filter,
  }) async {
    developer.log(
      'A obter reservas para cliente $clientId.',
      name: 'ReservationRepositoryImpl',
    );
    try {
      return await _firestoreService.getCollectionQuery(
        path: 'reservations',
        queryBuilder: (collection) {
          final isDescending = filter?.sortOrder != SortOrder.ascending;
          var query = collection
              .where('clientId', isEqualTo: clientId)
              .orderBy('scheduledAt', descending: isDescending);
          if (filter?.status != null) {
            query = query.where('status', isEqualTo: filter!.status!.name);
          }
          final range = filter?.dateRange;
          if (range?.start != null) {
            query = query.where(
              'scheduledAt',
              isGreaterThanOrEqualTo: Timestamp.fromDate(range!.start!),
            );
          }
          if (range?.end != null) {
            query = query.where(
              'scheduledAt',
              isLessThanOrEqualTo: Timestamp.fromDate(range!.end!),
            );
          }
          return query;
        },
        fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
      );
    } on FirebaseException catch (error, stackTrace) {
      developer.log(
        'Falha ao obter reservas do cliente $clientId.',
        name: 'ReservationRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      if (error.code == 'permission-denied') {
        throw const ReservationAccessDeniedException();
      }
      throw ReservationFetchFailedException(
        error.message ?? 'Falha ao obter reservas.',
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha inesperada ao obter reservas do cliente $clientId.',
        name: 'ReservationRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      throw const ReservationFetchFailedException(
        'Falha inesperada ao obter reservas.',
      );
    }
  }

  @override
  Future<List<Reservation>> fetchReservationsForDriver({
    required String driverId,
    required DateTime start,
    required DateTime end,
  }) async {
    developer.log(
      'A obter reservas para motorista $driverId.',
      name: 'ReservationRepositoryImpl',
    );
    try {
      return await _firestoreService.getCollectionQuery(
        path: 'reservations',
        queryBuilder: (collection) => collection
            .where('assignedDriverId', isEqualTo: driverId)
            .where(
              'scheduledAt',
              isGreaterThanOrEqualTo: Timestamp.fromDate(start),
            )
            .where(
              'scheduledAt',
              isLessThanOrEqualTo: Timestamp.fromDate(end),
            )
            .orderBy('scheduledAt', descending: false),
        fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
      );
    } on FirebaseException catch (error, stackTrace) {
      if (!_isMissingIndexError(error)) {
        rethrow;
      }
      developer.log(
        'Índice Firestore ausente para reservas do motorista; a usar fallback local.',
        name: 'ReservationRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      final candidateReservations = await _firestoreService.getCollectionQuery(
        path: 'reservations',
        queryBuilder: (collection) =>
            collection.where('assignedDriverId', isEqualTo: driverId),
        fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
      );
      final filteredReservations = candidateReservations
          .where(
            (reservation) =>
                !reservation.scheduledAt.isBefore(start) &&
                !reservation.scheduledAt.isAfter(end),
          )
          .toList(growable: false);
      developer.log(
        'Fallback local de reservas do motorista aplicado '
        '(candidatos=${candidateReservations.length}, filtrados=${filteredReservations.length}).',
        name: 'ReservationRepositoryImpl',
      );
      return filteredReservations;
    }
  }

  @override
  Future<void> createReservation(Reservation reservation) {
    final path = _reservationPath(reservation.id);
    developer.log(
      'A criar reserva em $path.',
      name: 'ReservationRepositoryImpl',
    );
    return _firestoreService.setDocument(
      path: path,
      value: reservation,
      toFirestore: _mapper.toCreateJson,
    );
  }

  @override
  Future<void> updateReservation(Reservation reservation) {
    final path = _reservationPath(reservation.id);
    developer.log(
      'A atualizar reserva em $path.',
      name: 'ReservationRepositoryImpl',
    );
    return _firestoreService.updateDocument(
      path: path,
      data: _mapper.toUpdateJson(reservation),
    );
  }

  @override
  Future<RecurringReservationSeriesResult> createRecurringReservationSeries({
    required RecurringReservationSeriesRequest request,
  }) async {
    developer.log(
      'A criar série recorrente para cliente via callable.',
      name: 'ReservationRepositoryImpl',
    );
    return _recurringSeriesRepository.create(
      request: request,
    );
  }

  @override
  Future<RecurringReservationSeriesResult> updateRecurringReservationSeries({
    required RecurringReservationSeriesRequest request,
  }) async {
    if (request.seriesId == null || request.seriesId!.isEmpty) {
      throw ArgumentError('seriesId é obrigatório para atualizar série.');
    }
    developer.log(
      'A atualizar série recorrente ${request.seriesId} via callable.',
      name: 'ReservationRepositoryImpl',
    );
    return _recurringSeriesRepository.update(
      request: request,
    );
  }

  @override
  Future<RecurringReservationSeriesResult> cancelRecurringReservationSeries({
    required RecurringReservationSeriesCancelRequest request,
  }) async {
    developer.log(
      'A cancelar série recorrente ${request.seriesId} via callable.',
      name: 'ReservationRepositoryImpl',
    );
    return _recurringSeriesRepository.cancel(
      request: request,
    );
  }

  String _reservationPath(String reservationId) {
    return 'reservations/$reservationId';
  }

  bool _isMissingIndexError(FirebaseException error) {
    return error.code == 'failed-precondition';
  }
}
