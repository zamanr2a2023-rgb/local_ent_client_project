import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/tariff.dart';
import '../../domain/repositories/tariff_repository.dart';
import '../mappers/tariff_firestore_mapper.dart';

class TariffRepositoryImpl implements TariffRepository {
  TariffRepositoryImpl(this._firestoreService, this._mapper);

  final FirestoreService _firestoreService;
  final TariffFirestoreMapper _mapper;

  @override
  Future<Tariff?> fetchTariff(String tariffId) {
    final path = _tariffPath(tariffId);
    developer.log(
      'A obter tarifa em $path.',
      name: 'TariffRepositoryImpl',
    );
    return _firestoreService.getDocument(
      path: path,
      fromFirestore: (json) => _mapper.fromJson(json, id: tariffId),
    );
  }

  @override
  Future<void> createTariff(Tariff tariff) {
    final path = _tariffPath(tariff.id);
    developer.log(
      'A criar tarifa em $path.',
      name: 'TariffRepositoryImpl',
    );
    return _firestoreService.setDocument(
      path: path,
      value: tariff,
      toFirestore: _mapper.toCreateJson,
    );
  }

  @override
  Future<void> upsertTariff(Tariff tariff) {
    final path = _tariffPath(tariff.id);
    developer.log(
      'A guardar tarifa em $path.',
      name: 'TariffRepositoryImpl',
    );
    return _firestoreService.setDocument(
      path: path,
      value: tariff,
      toFirestore: _mapper.toUpdateJson,
      options: SetOptions(merge: true),
    );
  }

  String _tariffPath(String tariffId) {
    return 'tariffs/$tariffId';
  }
}
