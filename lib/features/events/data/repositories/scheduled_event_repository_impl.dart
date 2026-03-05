import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/scheduled_event.dart';
import '../../domain/entities/scheduled_event_status.dart';
import '../../domain/repositories/scheduled_event_repository.dart';
import '../mappers/scheduled_event_firestore_mapper.dart';

class ScheduledEventRepositoryImpl implements ScheduledEventRepository {
  ScheduledEventRepositoryImpl(this._firestoreService, this._mapper);

  final FirestoreService _firestoreService;
  final ScheduledEventFirestoreMapper _mapper;

  @override
  Future<void> createEvent(ScheduledEvent event) {
    final path = _eventPath(event.id);
    developer.log(
      'A criar evento em $path.',
      name: 'ScheduledEventRepositoryImpl',
    );
    return _firestoreService.setDocument(
      path: path,
      value: event,
      toFirestore: _mapper.toCreateJson,
    );
  }

  @override
  Future<List<ScheduledEvent>> fetchDriverEvents({
    required String driverId,
    required DateTime start,
    required DateTime end,
  }) {
    developer.log(
      'A obter eventos do motorista $driverId.',
      name: 'ScheduledEventRepositoryImpl',
    );
    return _firestoreService.getCollectionQuery(
      path: 'events',
      queryBuilder: (collection) => collection
          .where('targetType', isEqualTo: 'driver')
          .where('targetIds', arrayContains: driverId)
          .where('status', isEqualTo: ScheduledEventStatus.scheduled.name)
          .where(
            'scheduledAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(start),
          )
          .where(
            'scheduledAt',
            isLessThanOrEqualTo: Timestamp.fromDate(end),
          )
          .orderBy('scheduledAt'),
      fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
    );
  }

  @override
  Future<List<ScheduledEvent>> fetchBroadcastEvents({
    required DateTime start,
    required DateTime end,
  }) {
    developer.log(
      'A obter eventos broadcast.',
      name: 'ScheduledEventRepositoryImpl',
    );
    return _firestoreService.getCollectionQuery(
      path: 'events',
      queryBuilder: (collection) => collection
          .where('targetType', isEqualTo: 'broadcast')
          .where('status', isEqualTo: ScheduledEventStatus.scheduled.name)
          .where(
            'scheduledAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(start),
          )
          .where(
            'scheduledAt',
            isLessThanOrEqualTo: Timestamp.fromDate(end),
          )
          .orderBy('scheduledAt'),
      fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
    );
  }

  String _eventPath(String eventId) {
    return 'events/$eventId';
  }
}
