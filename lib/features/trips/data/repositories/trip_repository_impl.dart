import 'dart:developer' as developer;

import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/trip.dart';
import '../../domain/repositories/trip_repository.dart';
import '../mappers/trip_firestore_mapper.dart';

class TripRepositoryImpl implements TripRepository {
  TripRepositoryImpl(this._firestoreService, this._mapper);

  final FirestoreService _firestoreService;
  final TripFirestoreMapper _mapper;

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
    return _firestoreService.setDocument(
      path: path,
      value: trip,
      toFirestore: _mapper.toCreateJson,
    );
  }

  String _tripPath(String tripId) {
    return 'trips/$tripId';
  }
}
