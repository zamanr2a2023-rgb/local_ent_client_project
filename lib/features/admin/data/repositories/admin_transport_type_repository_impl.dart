import 'dart:developer' as developer;

import 'package:cloud_functions/cloud_functions.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/functions_service.dart';
import '../../domain/entities/admin_transport_type.dart';
import '../../domain/entities/admin_transport_type_draft.dart';
import '../../domain/entities/admin_transport_type_update.dart';
import '../../domain/entities/admin_transport_type_update_result.dart';
import '../../domain/repositories/admin_transport_type_repository.dart';
import '../mappers/admin_transport_type_firestore_mapper.dart';

class AdminTransportTypeRepositoryImpl implements AdminTransportTypeRepository {
  AdminTransportTypeRepositoryImpl(
    this._firestoreService,
    this._functionsService,
    this._mapper,
  );

  final FirestoreService _firestoreService;
  final FunctionsService _functionsService;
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
      'A criar tipo de transporte ${draft.name} via callable.',
      name: 'AdminTransportTypeRepositoryImpl',
    );
    return _functionsService.call<void>(
      name: 'createTransportType',
      parameters: <String, dynamic>{
        'name': draft.name,
        'description': draft.description,
        'initialBaseFare': draft.initialBaseFare.toJson(),
        'packagePriceMultiplierBasisPoints':
            draft.packagePriceMultiplierBasisPoints,
      },
    );
  }

  @override
  Future<AdminTransportTypeUpdateResult> updateTransportType(
    AdminTransportTypeUpdate update,
  ) async {
    developer.log(
      'A atualizar tipo de transporte ${update.id} via callable.',
      name: 'AdminTransportTypeRepositoryImpl',
    );
    try {
      final response = await _functionsService.call<Map<String, dynamic>>(
        name: 'updateTransportType',
        parameters: <String, dynamic>{
          'id': update.id,
          'name': update.name,
          'description': update.description,
          'baseFare': update.baseFare.toJson(),
          'packagePriceMultiplierBasisPoints':
              update.packagePriceMultiplierBasisPoints,
        },
      );
      final payload = response ?? <String, dynamic>{};
      final result = AdminTransportTypeUpdateResult(
        matchedVehicles: _toInt(payload['matchedVehicles']),
        updatedVehicles: _toInt(payload['updatedVehicles']),
        failedVehicles: _toInt(payload['failedVehicles']),
        backfillCompleted: payload['backfillCompleted'] == true,
      );
      developer.log(
        'Tipo de transporte ${update.id} atualizado. '
        'matched=${result.matchedVehicles}, '
        'updated=${result.updatedVehicles}, '
        'failed=${result.failedVehicles}, '
        'backfillCompleted=${result.backfillCompleted}.',
        name: 'AdminTransportTypeRepositoryImpl',
      );
      return result;
    } on FirebaseFunctionsException catch (error, stackTrace) {
      developer.log(
        'Falha callable updateTransportType: ${error.code} ${error.message}.',
        name: 'AdminTransportTypeRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  int _toInt(Object? value) {
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }
}
