import 'dart:developer' as developer;

import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/reservation.dart';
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

  String _reservationPath(String reservationId) {
    return 'reservations/$reservationId';
  }
}
