import 'dart:developer' as developer;

import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/admin_transport_type.dart';
import '../../domain/entities/admin_transport_type_draft.dart';
import '../../domain/repositories/admin_transport_type_repository.dart';
import '../mappers/admin_transport_type_firestore_mapper.dart';

class AdminTransportTypeRepositoryImpl
    implements AdminTransportTypeRepository {
  AdminTransportTypeRepositoryImpl(this._firestoreService, this._mapper);

  final FirestoreService _firestoreService;
  final AdminTransportTypeFirestoreMapper _mapper;

  @override
  Stream<List<AdminTransportType>> watchTransportTypes() {
    developer.log(
      'A observar tipos de transporte.',
      name: 'AdminTransportTypeRepositoryImpl',
    );
    return _firestoreService.streamCollection(
      path: 'transport_types',
      queryBuilder: (collection) => collection.orderBy('name'),
      fromFirestore: _mapper.fromJson,
    );
  }

  @override
  Future<void> createTransportType(AdminTransportTypeDraft draft) {
    developer.log(
      'A criar tipo de transporte ${draft.id}.',
      name: 'AdminTransportTypeRepositoryImpl',
    );
    final path = 'transport_types/${draft.id}';
    return _firestoreService.setDocument<Map<String, dynamic>>(
      path: path,
      value: _mapper.toCreateJson(draft),
      toFirestore: (value) => value,
    );
  }
}
