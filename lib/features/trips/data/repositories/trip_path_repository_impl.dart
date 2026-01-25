import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/trip_path_point.dart';
import '../../domain/repositories/trip_path_repository.dart';
import '../mappers/trip_path_point_firestore_mapper.dart';

class TripPathRepositoryImpl implements TripPathRepository {
  TripPathRepositoryImpl(this._firestoreService, this._mapper);

  final FirestoreService _firestoreService;
  final TripPathPointFirestoreMapper _mapper;

  @override
  Future<void> appendTripPathPoint({
    required String tripId,
    required TripPathPoint point,
  }) async {
    final collectionPath = 'trips/$tripId/pathPoints';
    final pointId = _firestoreService.generateDocumentId(collectionPath);
    await _firestoreService.setDocument(
      path: '$collectionPath/$pointId',
      value: point,
      toFirestore: _mapper.toJson,
    );
  }

  @override
  Future<List<TripPathPoint>> fetchTripPathPoints(String tripId) async {
    final points = await _firestoreService.getCollectionQuery(
      path: 'trips/$tripId/pathPoints',
      queryBuilder: (collection) =>
          collection.orderBy('timestamp', descending: false),
      fromFirestore: (json, _) => _mapper.fromJson(json),
    );
    return points.whereType<TripPathPoint>().toList();
  }
}
