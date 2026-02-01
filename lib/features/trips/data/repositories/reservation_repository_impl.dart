import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/reservation.dart';
import '../../domain/exceptions/reservation_fetch_exceptions.dart';
import '../../domain/repositories/reservation_repository.dart';
import '../mappers/reservation_firestore_mapper.dart';

class ReservationRepositoryImpl implements ReservationRepository {
  ReservationRepositoryImpl(this._firestoreService, this._mapper);

  final FirestoreService _firestoreService;
  final ReservationFirestoreMapper _mapper;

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
  Future<List<Reservation>> fetchReservationsForClient(String clientId) async {
    developer.log(
      'A obter reservas para cliente $clientId.',
      name: 'ReservationRepositoryImpl',
    );
    try {
      return await _firestoreService.getCollectionQuery(
        path: 'reservations',
        queryBuilder: (collection) => collection
            .where('clientId', isEqualTo: clientId)
            .orderBy('scheduledAt', descending: true),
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
  }) {
    developer.log(
      'A obter reservas para motorista $driverId.',
      name: 'ReservationRepositoryImpl',
    );
    return _firestoreService.getCollectionQuery(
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

  String _reservationPath(String reservationId) {
    return 'reservations/$reservationId';
  }
}
