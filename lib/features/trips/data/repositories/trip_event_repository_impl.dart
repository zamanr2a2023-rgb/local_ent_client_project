import 'dart:developer' as developer;

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/network/queued_write_executor.dart';
import '../../domain/entities/trip_event.dart';
import '../../domain/repositories/trip_event_repository.dart';
import '../mappers/trip_event_firestore_mapper.dart';

class TripEventRepositoryImpl implements TripEventRepository {
  TripEventRepositoryImpl(
    this._firestoreService,
    this._mapper,
    this._writeExecutor,
  );

  final FirestoreService _firestoreService;
  final TripEventFirestoreMapper _mapper;
  final QueuedWriteExecutor _writeExecutor;

  @override
  Future<TripEvent?> fetchEvent({
    required String tripId,
    required String eventId,
  }) {
    final path = _eventPath(tripId, eventId);
    developer.log(
      'A obter evento de viagem em $path.',
      name: 'TripEventRepositoryImpl',
    );
    return _firestoreService.getDocument(
      path: path,
      fromFirestore: (json) => _mapper.fromJson(
        json,
        id: eventId,
        tripId: tripId,
      ),
    );
  }

  @override
  Future<void> recordEvent(TripEvent event) {
    final path = _eventPath(event.tripId, event.id);
    developer.log(
      'A registar evento de viagem em $path.',
      name: 'TripEventRepositoryImpl',
    );
    return _writeExecutor.execute(
      description: 'Registar evento $path',
      action: () => _firestoreService.setDocument(
        path: path,
        value: event,
        toFirestore: _mapper.toCreateJson,
      ),
    );
  }

  String _eventPath(String tripId, String eventId) {
    return 'tripEvents/$tripId/events/$eventId';
  }
}
