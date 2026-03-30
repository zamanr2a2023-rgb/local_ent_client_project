import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/reservation.dart';
import '../../domain/entities/reservation_source.dart';
import '../../domain/repositories/reservation_repository.dart';
import '../mappers/reservation_firestore_mapper.dart';

class ReservationRepositoryImpl implements ReservationRepository {
  ReservationRepositoryImpl(
    this._firestoreService,
    this._mapper,
  );

  final FirestoreService _firestoreService;
  final ReservationFirestoreMapper _mapper;
  static const _operationalReservationStatuses = <String>[
    'scheduled',
    'pending',
    'confirmed',
  ];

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
  Stream<List<Reservation>> watchUpcomingOperationalReservations() {
    developer.log(
      'A subscrever reservas operacionais futuras.',
      name: 'ReservationRepositoryImpl',
    );
    return _firestoreService
        .streamCollection(
          path: 'reservations',
          queryBuilder: (collection) => collection
              .where(
                'source',
                isEqualTo: ReservationSource.internalStaff.value,
              )
              .where('status', whereIn: _operationalReservationStatuses)
              .orderBy('scheduledAt', descending: false),
          fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
        )
        .map((reservations) {
          final now = DateTime.now();
          return reservations
              .where((reservation) => !reservation.scheduledAt.isBefore(now))
              .toList(growable: false);
        });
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

  bool _isMissingIndexError(FirebaseException error) {
    return error.code == 'failed-precondition';
  }
}
