import 'dart:developer' as developer;

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/validation/firestore_schema_validation_exception.dart';
import '../../domain/entities/trip_driver_contact.dart';
import '../../domain/repositories/trip_driver_contact_repository.dart';
import '../mappers/trip_driver_contact_snapshot_firestore_mapper.dart';

class TripDriverContactRepositoryImpl implements TripDriverContactRepository {
  TripDriverContactRepositoryImpl(this._firestoreService, this._mapper);

  final FirestoreService _firestoreService;
  final TripDriverContactSnapshotFirestoreMapper _mapper;

  static const _snapshotCollection = 'driverContactSnapshots';

  @override
  Future<TripDriverContact?> fetchContactSnapshot(String tripId) async {
    final path = 'trips/$tripId/$_snapshotCollection/$tripId';
    try {
      final contact = await _firestoreService.getDocument(
        path: path,
        fromFirestore: _mapper.fromJson,
      );
      if (contact == null) {
        developer.log(
          'Snapshot de contacto indisponível para a viagem $tripId.',
          name: 'TripDriverContactRepository',
        );
      }
      return contact;
    } on FirestoreSchemaValidationException {
      rethrow;
    } catch (error) {
      developer.log(
        'Erro ao obter snapshot de contacto para $tripId: $error',
        name: 'TripDriverContactRepository',
      );
      return null;
    }
  }
}
