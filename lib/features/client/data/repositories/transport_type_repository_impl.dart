import 'dart:developer' as developer;

import '../../domain/entities/transport_type.dart';
import '../../domain/repositories/transport_type_repository.dart';
import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/validation/firestore_schema_validation_exception.dart';
import '../config/transport_type_catalog.dart';
import '../mappers/transport_type_firestore_mapper.dart';

class TransportTypeRepositoryImpl implements TransportTypeRepository {
  TransportTypeRepositoryImpl(
    this._firestoreService,
    this._mapper,
    this._catalog,
  );

  final FirestoreService _firestoreService;
  final TransportTypeFirestoreMapper _mapper;
  final TransportTypeCatalog _catalog;

  @override
  Future<List<TransportType>> fetchTransportTypes() async {
    try {
      final types = await _firestoreService.getCollection<TransportType>(
        path: 'transport_types',
        fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
      );
      if (types.isEmpty) {
        developer.log(
          'Coleção de tipos de transporte vazia.',
          name: 'TransportTypeRepositoryImpl',
        );
      }
      return types;
    } on FirestoreSchemaValidationException {
      rethrow;
    } catch (error) {
      developer.log(
        'Erro ao obter tipos de transporte: $error',
        name: 'TransportTypeRepositoryImpl',
      );
      return _catalog.types;
    }
  }

  @override
  Future<TransportType> getDefaultTransportType() async {
    return _catalog.defaultType();
  }
}
