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
  }) async {
    developer.log(
      'A obter eventos do motorista $driverId.',
      name: 'ScheduledEventRepositoryImpl',
    );
    try {
      return await _firestoreService.getCollectionQuery(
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
    } on FirebaseException catch (error, stackTrace) {
      if (!_isMissingIndexError(error)) {
        rethrow;
      }
      developer.log(
        'Índice Firestore ausente para eventos do motorista; a usar fallback local.',
        name: 'ScheduledEventRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      final candidateEvents = await _firestoreService.getCollectionQuery(
        path: 'events',
        queryBuilder: (collection) =>
            collection.where('targetIds', arrayContains: driverId),
        fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
      );
      final filteredEvents = candidateEvents
          .where(
            (event) => _matchesDriverEventWindow(
              event: event,
              driverId: driverId,
              start: start,
              end: end,
            ),
          )
          .toList(growable: false);
      developer.log(
        'Fallback local de eventos do motorista aplicado '
        '(candidatos=${candidateEvents.length}, filtrados=${filteredEvents.length}).',
        name: 'ScheduledEventRepositoryImpl',
      );
      return filteredEvents;
    }
  }

  @override
  Future<List<ScheduledEvent>> fetchBroadcastEvents({
    required DateTime start,
    required DateTime end,
  }) async {
    developer.log(
      'A obter eventos broadcast.',
      name: 'ScheduledEventRepositoryImpl',
    );
    try {
      return await _firestoreService.getCollectionQuery(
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
    } on FirebaseException catch (error, stackTrace) {
      if (!_isMissingIndexError(error)) {
        rethrow;
      }
      developer.log(
        'Índice Firestore ausente para eventos broadcast; a usar fallback local.',
        name: 'ScheduledEventRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      final candidateEvents = await _firestoreService.getCollectionQuery(
        path: 'events',
        queryBuilder: (collection) =>
            collection.where('targetType', isEqualTo: 'broadcast'),
        fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
      );
      final filteredEvents = candidateEvents
          .where(
            (event) => _matchesBroadcastEventWindow(
              event: event,
              start: start,
              end: end,
            ),
          )
          .toList(growable: false);
      developer.log(
        'Fallback local de eventos broadcast aplicado '
        '(candidatos=${candidateEvents.length}, filtrados=${filteredEvents.length}).',
        name: 'ScheduledEventRepositoryImpl',
      );
      return filteredEvents;
    }
  }

  String _eventPath(String eventId) {
    return 'events/$eventId';
  }

  bool _isMissingIndexError(FirebaseException error) {
    return error.code == 'failed-precondition';
  }

  bool _matchesDriverEventWindow({
    required ScheduledEvent event,
    required String driverId,
    required DateTime start,
    required DateTime end,
  }) {
    final targetIds = event.targetIds ?? const <String>[];
    return event.targetType.name == 'driver' &&
        targetIds.contains(driverId) &&
        _matchesScheduledWindow(event: event, start: start, end: end);
  }

  bool _matchesBroadcastEventWindow({
    required ScheduledEvent event,
    required DateTime start,
    required DateTime end,
  }) {
    return event.targetType.name == 'broadcast' &&
        _matchesScheduledWindow(event: event, start: start, end: end);
  }

  bool _matchesScheduledWindow({
    required ScheduledEvent event,
    required DateTime start,
    required DateTime end,
  }) {
    return event.status == ScheduledEventStatus.scheduled &&
        !event.scheduledAt.isBefore(start) &&
        !event.scheduledAt.isAfter(end);
  }
}
